namespace RouteOptimizer.Infrastructure.Routing;

using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Optimization;

public sealed class ValhallaOptions
{
    /// <summary>Base URL of the Valhalla instance holding each country's roads, e.g. { "NP": "http://valhalla-np:8002" }.</summary>
    public Dictionary<string, string> Endpoints { get; set; } = new(StringComparer.OrdinalIgnoreCase);
    /// <summary>Points per side of one matrix request. Valhalla's default limit is 2,500 pairs, i.e. 50 × 50.</summary>
    public int BlockSize { get; set; } = 50;
    public int TimeoutSeconds { get; set; } = 30;
}

/// <summary>
/// Road travel times from a self-hosted Valhalla (OpenStreetMap; knows one-way streets and turn restrictions).
/// Big matrices are fetched in blocks. When Valhalla is down or not configured, straight-line estimates are used and
/// the answer says so; a pair Valhalla cannot route (an island, a gated road) gets a straight-line estimate too.
/// </summary>
public sealed class ValhallaMatrixProvider(HttpClient http, IOptions<ValhallaOptions> options, ILogger<ValhallaMatrixProvider> log) : ITravelMatrixProvider
{
    public async Task<TravelMatrix> GetAsync(IReadOnlyList<PointDto> points, string countryCode, CancellationToken ct)
    {
        var fallback = StraightLineMatrix.Build(points, countryCode);
        if (!options.Value.Endpoints.TryGetValue(countryCode, out var baseUrl) || string.IsNullOrWhiteSpace(baseUrl)) return fallback;

        var n = points.Count;
        var secs = new int[n, n];
        var meters = new int[n, n];
        var block = Math.Max(1, options.Value.BlockSize);
        try
        {
            for (var si = 0; si < n; si += block)
                for (var ti = 0; ti < n; ti += block)
                {
                    var src = Enumerable.Range(si, Math.Min(block, n - si)).ToList();
                    var tgt = Enumerable.Range(ti, Math.Min(block, n - ti)).ToList();
                    await FetchBlockAsync(baseUrl.TrimEnd('/'), points, src, tgt, secs, meters, fallback, ct);
                }
            return new TravelMatrix(secs, meters, false);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException or JsonException or InvalidOperationException && !ct.IsCancellationRequested)
        {
            log.LogWarning("Valhalla unavailable ({Error}); using straight-line estimates", ex.GetType().Name);
            return fallback;
        }
    }

    private async Task FetchBlockAsync(string baseUrl, IReadOnlyList<PointDto> pts, List<int> src, List<int> tgt, int[,] secs, int[,] meters, TravelMatrix fallback, CancellationToken ct)
    {
        object Loc(int i) => new { lat = pts[i].Lat, lon = pts[i].Lng };
        var body = new { sources = src.Select(Loc), targets = tgt.Select(Loc), costing = "auto", verbose = true, units = "kilometers" };
        using var cts = CancellationTokenSource.CreateLinkedTokenSource(ct);
        cts.CancelAfter(TimeSpan.FromSeconds(options.Value.TimeoutSeconds));
        using var res = await http.PostAsJsonAsync($"{baseUrl}/sources_to_targets", body, cts.Token);
        if (!res.IsSuccessStatusCode) throw new HttpRequestException($"Valhalla {(int)res.StatusCode}");
        using var doc = await res.Content.ReadFromJsonAsync<JsonDocument>(cts.Token) ?? throw new JsonException("empty");
        var rows = doc.RootElement.GetProperty("sources_to_targets");
        for (var a = 0; a < src.Count; a++)
        {
            var row = rows[a];
            for (var b = 0; b < tgt.Count; b++)
            {
                var (i, j) = (src[a], tgt[b]);
                if (i == j) continue;
                var cell = row[b];
                if (cell.TryGetProperty("time", out var t) && t.ValueKind == JsonValueKind.Number &&
                    cell.TryGetProperty("distance", out var d) && d.ValueKind == JsonValueKind.Number)
                {
                    secs[i, j] = (int)Math.Round(t.GetDouble());
                    meters[i, j] = (int)Math.Round(d.GetDouble() * 1000);
                }
                else
                {
                    secs[i, j] = fallback.Seconds[i, j];
                    meters[i, j] = fallback.Meters[i, j];
                }
            }
        }
    }
}
