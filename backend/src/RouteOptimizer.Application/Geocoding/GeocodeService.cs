namespace RouteOptimizer.Application.Geocoding;

using RouteOptimizer.Application.Auth;
using RouteOptimizer.Application.Common;

public sealed record GeocodeResultDto(
    string Label, string? Name, IReadOnlyList<string> Lines, AddressDto Address, double Lat, double Lng, string Precision, string LocationStatus);

public sealed record AddressDto(string Line1, string Line2, string Locality, string City, string Region, string Postcode, string CountryCode);

/// <summary>
/// Address search for the supported countries. Results outside the driver's country are dropped, house-level
/// matches are listed before street and area matches, and every result says whether the driver must confirm the pin.
/// </summary>
public sealed class GeocodeService(IGeocoder geocoder)
{
    public async Task<IReadOnlyList<GeocodeResultDto>> SearchAsync(string? text, string countryCode, double? lat, double? lng, int limit, string? lang, CancellationToken ct)
    {
        var cc = CheckCountry(countryCode);
        var q = (text ?? "").Trim();
        if (q.Length < 2) return [];
        if (q.Length > 200) throw AppError.Validation("Search text is too long.");
        limit = Math.Clamp(limit, 1, 10);

        if (cc == "AU" && Domain.Addresses.AuStreetQuery.Parse(q) is { } typed)
            return await SearchAuStreetAsync(typed, lat, lng, limit, Lang(lang), ct);

        var raw = await geocoder.SearchAsync(new GeocodeQuery(q, cc, lat, lng, limit * 2, Lang(lang)), ct);
        return raw
            .Where(c => string.Equals(c.Address.CountryCode, cc, StringComparison.OrdinalIgnoreCase))
            .Select((c, i) => (c, i))
            .OrderBy(x => Rank(x.c.Precision)).ThenBy(x => x.i) // keep the geocoder's relevance order within a precision
            .Select(x => ToDto(x.c))
            .DistinctBy(d => (d.Label, Math.Round(d.Lat, 4), Math.Round(d.Lng, 4)))
            .Take(limit)
            .ToList();
    }

    /// <summary>"1/54 Hill St": search the building, the unit as typed (some are mapped) and the street on its own.</summary>
    private async Task<IReadOnlyList<GeocodeResultDto>> SearchAuStreetAsync(
        Domain.Addresses.AuStreetQuery typed, double? lat, double? lng, int limit, string lang, CancellationToken ct)
    {
        const int Pool = 50; // the right street is often below suburbs of the same name
        Task<IReadOnlyList<GeocodeCandidate>> Find(string text) => geocoder.SearchAsync(new GeocodeQuery(text, "AU", lat, lng, Pool, lang), ct);

        var building = Find(typed.WithoutUnit);
        var unit = typed.Unit.Length > 0 ? Find($"{typed.Number} {typed.Street}") : Task.FromResult<IReadOnlyList<GeocodeCandidate>>([]);
        var street = typed.Street.Length >= 3 ? Find(typed.Street) : Task.FromResult<IReadOnlyList<GeocodeCandidate>>([]);
        await Task.WhenAll(building, unit, street);
        var found = building.Result.Concat(unit.Result).Concat(street.Result);

        return AuStreetRanker.Rank(typed, found.Where(c => string.Equals(c.Address.CountryCode, "AU", StringComparison.OrdinalIgnoreCase)))
            .Select(ToDto)
            .DistinctBy(d => d.Label)
            .Take(limit)
            .ToList();
    }

    public async Task<GeocodeResultDto?> ReverseAsync(double lat, double lng, string countryCode, string? lang, CancellationToken ct)
    {
        if (Math.Abs(lat) > 90 || Math.Abs(lng) > 180) throw AppError.Validation("Position is out of range.");
        var cc = CheckCountry(countryCode);
        var c = await geocoder.ReverseAsync(lat, lng, cc, Lang(lang), ct);
        if (c is null) return null;
        // A pin the driver placed is exact by definition: we keep their point and only borrow the address text.
        return ToDto(c with { Lat = lat, Lng = lng }) with { LocationStatus = Domain.Entities.LocationStatuses.Exact };
    }

    private static int Rank(string precision) => precision switch
    {
        Precisions.House => 0,
        Precisions.Street => 1,
        _ => 2,
    };

    private static string CheckCountry(string? cc)
    {
        if (!SupportedCountries.IsSupported(cc)) throw AppError.Validation("Country must be NP or AU.");
        return cc!.ToUpperInvariant();
    }

    private static string Lang(string? lang) => lang is "en" or "ne" ? lang : "en";

    private static GeocodeResultDto ToDto(GeocodeCandidate c)
    {
        var a = c.Address;
        return new GeocodeResultDto(
            c.Label, c.Name, Domain.Addresses.AddressFormatter.Lines(a),
            new AddressDto(a.Line1, a.Line2, a.Locality, a.City, a.Region, a.Postcode, a.CountryCode.ToUpperInvariant()),
            c.Lat, c.Lng, c.Precision, c.LocationStatus);
    }
}
