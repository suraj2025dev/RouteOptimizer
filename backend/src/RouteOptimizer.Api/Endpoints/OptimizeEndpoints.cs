namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Application.Auth;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Optimization;

public static class OptimizeEndpoints
{
    public static void MapOptimize(this IEndpointRouteBuilder app)
    {
        app.MapPost("/v1/optimize", async (OptimizeRequest req, IRouteSolver solver, CancellationToken ct) =>
        {
            if (!SupportedCountries.IsSupported(req.CountryCode)) throw AppError.Validation("Country must be NP or AU.");
            return Results.Ok(await solver.SolveAsync(req with { CountryCode = req.CountryCode.ToUpperInvariant() }, ct));
        }).RequireAuthorization().RequireRateLimiting("optimize");
    }
}
