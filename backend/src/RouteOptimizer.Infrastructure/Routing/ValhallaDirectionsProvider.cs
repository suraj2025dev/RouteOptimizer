namespace RouteOptimizer.Infrastructure.Routing;

using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Navigation;

/// <summary>Turn-by-turn directions from the same self-hosted Valhalla that gives the optimiser its road times.</summary>
public sealed class ValhallaDirectionsProvider(HttpClient http, IOptions<ValhallaOptions> options) : IDirectionsProvider
{
    public async Task<DirectionsResponse> GetAsync(DirectionsRequest req, CancellationToken ct)
    {
        if (!options.Value.Endpoints.TryGetValue(req.CountryCode, out var baseUrl) || string.IsNullOrWhiteSpace(baseUrl))
            throw new DirectionsUnavailableException("In-app directions are not set up on the server.");
        object from = req.Heading is double h
            ? new { lat = req.From.Lat, lon = req.From.Lng, heading = (int)Math.Round(h) % 360, heading_tolerance = 45 }
            : new { lat = req.From.Lat, lon = req.From.Lng };
        var body = new
        {
            locations = new[] { from, new { lat = req.To.Lat, lon = req.To.Lng } },
            costing = "auto",
            units = "kilometers",
            directions_options = new { units = "kilometers", language = "en-US" },
        };
        try
        {
            using var cts = CancellationTokenSource.CreateLinkedTokenSource(ct);
            cts.CancelAfter(TimeSpan.FromSeconds(options.Value.TimeoutSeconds));
            using var res = await http.PostAsJsonAsync($"{baseUrl.TrimEnd('/')}/route", body, cts.Token);
            if (res.StatusCode == System.Net.HttpStatusCode.BadRequest)
                throw new DirectionsUnavailableException("No road route was found to this stop. Try Google Maps or Waze.");
            if (!res.IsSuccessStatusCode) throw new DirectionsUnavailableException("Directions are not available right now.");
            using var doc = await res.Content.ReadFromJsonAsync<JsonDocument>(cts.Token) ?? throw new JsonException("empty");
            return Parse(doc.RootElement);
        }
        catch (Exception e) when (e is HttpRequestException or TaskCanceledException or JsonException && !ct.IsCancellationRequested)
        {
            throw new DirectionsUnavailableException("Directions are not available right now.");
        }
    }

    internal static DirectionsResponse Parse(JsonElement root)
    {
        var shape = new List<double[]>();
        var maneuvers = new List<ManeuverDto>();
        double dist = 0, time = 0;
        foreach (var leg in root.GetProperty("trip").GetProperty("legs").EnumerateArray())
        {
            var offset = shape.Count;
            var pts = Polyline6.Decode(leg.GetProperty("shape").GetString()!);
            shape.AddRange(pts);
            foreach (var m in leg.GetProperty("maneuvers").EnumerateArray())
            {
                string? S(string p) => m.TryGetProperty(p, out var v) ? v.GetString() : null;
                var streets = m.TryGetProperty("street_names", out var sn) ? sn.EnumerateArray().Select(x => x.GetString() ?? "").ToList() : [];
                var len = m.GetProperty("length").GetDouble() * 1000;
                var t = m.GetProperty("time").GetDouble();
                maneuvers.Add(new ManeuverDto(m.GetProperty("type").GetInt32(), S("instruction") ?? "", S("verbal_pre_transition_instruction"),
                    S("verbal_post_transition_instruction"), len, t, offset + m.GetProperty("begin_shape_index").GetInt32(),
                    offset + m.GetProperty("end_shape_index").GetInt32(), streets));
                dist += len; time += t;
            }
        }
        return new DirectionsResponse(shape, dist, time, maneuvers);
    }
}
