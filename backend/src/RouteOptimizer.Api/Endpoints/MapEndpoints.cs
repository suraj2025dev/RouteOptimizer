namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Auth;
using RouteOptimizer.Application.Geocoding;

public sealed class MapOptions
{
    /// <summary>MapLibre style URLs. Default: OpenFreeMap (free, no key, no request limit, worldwide).</summary>
    public string LightStyleUrl { get; set; } = "https://tiles.openfreemap.org/styles/liberty";
    public string DarkStyleUrl { get; set; } = "https://tiles.openfreemap.org/styles/dark";
    public string Attribution { get; set; } = "© OpenFreeMap © OpenMapTiles Data from OpenStreetMap";
}

public static class MapEndpoints
{
    // Where the map opens before the driver has a GPS fix.
    private static readonly Dictionary<string, object> CountryViews = new()
    {
        ["NP"] = new { lat = 27.7103, lng = 85.3222, zoom = 12.0, bounds = new[] { 80.0, 26.3, 88.3, 30.5 } },
        ["AU"] = new { lat = -33.8688, lng = 151.2093, zoom = 11.0, bounds = new[] { 112.9, -43.7, 153.7, -10.6 } },
    };

    public static void MapMaps(this IEndpointRouteBuilder app)
    {
        app.MapGet("/v1/map/config", (Microsoft.Extensions.Options.IOptions<MapOptions> o) => Results.Ok(new
        {
            o.Value.LightStyleUrl, o.Value.DarkStyleUrl, o.Value.Attribution,
            countries = SupportedCountries.All.Select(c => new { code = c, view = CountryViews[c] }),
        })).RequireAuthorization();

        var g = app.MapGroup("/v1/geocode").RequireAuthorization().RequireRateLimiting("geocode");
        g.MapGet("/search", async (string? q, string? country, double? lat, double? lng, int? limit, string? lang, HttpContext http, GeocodeService s, AuthService auth, CancellationToken ct) =>
        {
            var cc = country ?? (await auth.GetProfileAsync(http.User.UserId(), ct)).CountryCode;
            return Results.Ok(new { results = await s.SearchAsync(q, cc, lat, lng, limit ?? 6, lang, ct) });
        });
        g.MapGet("/reverse", async (double lat, double lng, string? country, string? lang, HttpContext http, GeocodeService s, AuthService auth, CancellationToken ct) =>
        {
            var cc = country ?? (await auth.GetProfileAsync(http.User.UserId(), ct)).CountryCode;
            return Results.Ok(new { result = await s.ReverseAsync(lat, lng, cc, lang, ct) });
        });
    }
}
