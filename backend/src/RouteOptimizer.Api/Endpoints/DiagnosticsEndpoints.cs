namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Diagnostics;

public static class DiagnosticsEndpoints
{
    public static void MapDiagnostics(this IEndpointRouteBuilder app)
    {
        // Open to signed-out phones too (a crash on the sign-in screen still matters); linked to the user when signed in.
        app.MapPost("/v1/diagnostics/crash", async (CrashReportRequest req, HttpContext http, CrashService s, CancellationToken ct) =>
        {
            Guid? user = http.User.Identity?.IsAuthenticated == true ? http.User.UserId() : null;
            await s.RecordAsync(user, req, ct);
            return Results.NoContent();
        }).AllowAnonymous().RequireRateLimiting("diagnostics");
    }
}
