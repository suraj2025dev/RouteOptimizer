namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Sync;

public static class SyncEndpoints
{
    public static void MapSync(this IEndpointRouteBuilder app)
    {
        var g = app.MapGroup("/v1/sync").RequireAuthorization();
        g.MapPost("/push", async (PushRequest req, HttpContext http, SyncService s, CancellationToken ct) =>
            Results.Ok(await s.PushAsync(http.User.UserId(), req, ct)));
        g.MapGet("/pull", async (long? since, int? limit, HttpContext http, SyncService s, CancellationToken ct) =>
            Results.Ok(await s.PullAsync(http.User.UserId(), since ?? 0, limit ?? 500, ct)));
    }
}
