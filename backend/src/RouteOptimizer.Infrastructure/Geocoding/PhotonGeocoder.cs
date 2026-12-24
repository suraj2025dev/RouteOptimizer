namespace RouteOptimizer.Infrastructure.Geocoding;

using System.Globalization;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Geocoding;
using RouteOptimizer.Domain.Addresses;

public sealed class PhotonOptions
{
    /// <summary>Base URL of the Photon instance holding each country's data, e.g. { "NP": "http://photon-np:2322" }.</summary>
    public Dictionary<string, string> Endpoints { get; set; } = new(StringComparer.OrdinalIgnoreCase);
    public int TimeoutSeconds { get; set; } = 6;
}

/// <summary>
/// Photon (OpenStreetMap search by komoot), self-hosted, one instance per country. Free to run and has no per-request
/// fee, which is why it is used instead of Google Places. Photon answers in GeoJSON; this maps it to our Address.
/// </summary>
public sealed class PhotonGeocoder(HttpClient http, IOptions<PhotonOptions> options, ILogger<PhotonGeocoder> log) : IGeocoder
{
    public async Task<IReadOnlyList<GeocodeCandidate>> SearchAsync(GeocodeQuery q, CancellationToken ct)
    {
        var url = $"{Base(q.CountryCode)}/api?q={Uri.EscapeDataString(q.Text)}&limit={q.Limit}&lang={PhotonLang(q.Language)}";
        if (q.BiasLat is double lat && q.BiasLng is double lng)
            url += $"&lat={lat.ToString(CultureInfo.InvariantCulture)}&lon={lng.ToString(CultureInfo.InvariantCulture)}";
        var doc = await GetAsync(url, ct);
        return Features(doc).Select(Map).Where(c => c is not null).Select(c => c!).ToList();
    }

    public async Task<GeocodeCandidate?> ReverseAsync(double lat, double lng, string countryCode, string language, CancellationToken ct)
    {
        var url = $"{Base(countryCode)}/reverse?lat={lat.ToString(CultureInfo.InvariantCulture)}&lon={lng.ToString(CultureInfo.InvariantCulture)}&limit=1&lang={PhotonLang(language)}";
        var doc = await GetAsync(url, ct);
        return Features(doc).Select(Map).FirstOrDefault(c => c is not null);
    }

    private string Base(string countryCode)
    {
        if (!options.Value.Endpoints.TryGetValue(countryCode, out var b) || string.IsNullOrWhiteSpace(b))
            throw new GeocodeUnavailableException($"No address search is configured for {countryCode}.");
        return b.TrimEnd('/');
    }

    // Photon has no Nepali; "default" returns names as mapped locally (Devanagari or Latin).
    private static string PhotonLang(string lang) => lang == "ne" ? "default" : "en";

    private async Task<JsonDocument> GetAsync(string url, CancellationToken ct)
    {
        using var cts = CancellationTokenSource.CreateLinkedTokenSource(ct);
        cts.CancelAfter(TimeSpan.FromSeconds(options.Value.TimeoutSeconds));
        try
        {
            using var res = await http.GetAsync(url, cts.Token);
            if (!res.IsSuccessStatusCode)
            {
                log.LogWarning("Photon answered {Status}", (int)res.StatusCode); // no query text in logs: it is customer data
                throw new GeocodeUnavailableException("Address search is not available right now.");
            }
            return await res.Content.ReadFromJsonAsync<JsonDocument>(cts.Token) ?? JsonDocument.Parse("{}");
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            log.LogWarning("Photon unreachable: {Error}", ex.GetType().Name);
            throw new GeocodeUnavailableException("Address search is not available right now.");
        }
    }

    private static IEnumerable<JsonElement> Features(JsonDocument doc) =>
        doc.RootElement.TryGetProperty("features", out var f) && f.ValueKind == JsonValueKind.Array ? f.EnumerateArray() : [];

    internal static GeocodeCandidate? Map(JsonElement feature)
    {
        if (!feature.TryGetProperty("geometry", out var g) || !g.TryGetProperty("coordinates", out var c) || c.GetArrayLength() < 2) return null;
        if (!feature.TryGetProperty("properties", out var p)) return null;
        var lng = c[0].GetDouble();
        var lat = c[1].GetDouble();

        string P(string n) => p.TryGetProperty(n, out var v) && v.ValueKind == JsonValueKind.String ? v.GetString()!.Trim() : "";
        var cc = P("countrycode").ToUpperInvariant();
        var type = P("type");
        var name = P("name");
        var house = P("housenumber");
        var street = P("street");
        var osmKey = P("osm_key");

        // Australian and Nepali style: number before the street ("12 Smith St").
        var line1 = Join(" ", house, street);
        var line2 = "";
        if (type == "street" && street.Length == 0) line1 = name; // the feature is the street itself
        else if (name.Length > 0 && !string.Equals(name, street, StringComparison.OrdinalIgnoreCase) && osmKey != "place" && type is not ("city" or "district" or "locality" or "county" or "state" or "country"))
        {
            // A named place (shop, building, office): the name helps the driver find it.
            if (line1.Length == 0) line1 = name; else line2 = name;
        }

        var city = P("city");
        var district = P("district");
        var locality = P("locality");
        var county = P("county");
        var state = P("state");
        string suburb, region;
        if (cc == "AU")
        {
            suburb = FirstNonEmpty(district, locality, city);
            region = state;
        }
        else
        {
            suburb = FirstNonEmpty(locality, district);
            region = FirstNonEmpty(county, state);
        }
        if (type is "city" or "district" or "locality" && line1.Length == 0 && suburb.Length == 0) suburb = name;

        var address = new Address
        {
            Line1 = line1, Line2 = line2, Locality = suburb, City = city, Region = region, Postcode = P("postcode"), CountryCode = cc,
        };
        var precision = house.Length > 0 || type == "house" ? Precisions.House
            : street.Length > 0 || type == "street" ? Precisions.Street
            : Precisions.Area;
        return new GeocodeCandidate(address, lat, lng, precision, AddressFormatter.SingleLine(address), name.Length > 0 ? name : null, "photon")
        {
            HouseNumber = house, Street = street.Length > 0 ? street : type == "street" ? name : "",
        };
    }

    private static string Join(string sep, params string[] parts) => string.Join(sep, parts.Where(x => x.Length > 0));
    private static string FirstNonEmpty(params string[] v) => v.FirstOrDefault(x => x.Length > 0) ?? "";
}
