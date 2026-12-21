namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Application.Auth;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Navigation;

public static class NavigationEndpoints
{
    public static void MapNavigation(this IEndpointRouteBuilder app)
    {
        app.MapPost("/v1/directions", async (DirectionsRequest req, IDirectionsProvider directions, CancellationToken ct) =>
        {
            if (!SupportedCountries.IsSupported(req.CountryCode)) throw AppError.Validation("Country must be NP or AU.");
            if (Math.Abs(req.From.Lat) > 90 || Math.Abs(req.To.Lat) > 90 || Math.Abs(req.From.Lng) > 180 || Math.Abs(req.To.Lng) > 180)
                throw AppError.Validation("Invalid coordinates.");
            return Results.Ok(await directions.GetAsync(req with { CountryCode = req.CountryCode.ToUpperInvariant() }, ct));
        }).RequireAuthorization().RequireRateLimiting("geocode");
    }
}
