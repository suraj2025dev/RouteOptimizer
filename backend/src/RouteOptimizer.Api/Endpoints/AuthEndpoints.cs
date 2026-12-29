namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Auth;

public static class AuthEndpoints
{
    public static void MapAuth(this IEndpointRouteBuilder app)
    {
        var g = app.MapGroup("/v1/auth").RequireRateLimiting("auth");
        g.MapPost("/register", async (RegisterRequest req, AuthService s, CancellationToken ct) => Results.Ok(await s.RegisterAsync(req, ct)));
        g.MapPost("/login", async (LoginRequest req, AuthService s, CancellationToken ct) => Results.Ok(await s.LoginAsync(req, ct)));
        g.MapPost("/refresh", async (RefreshRequest req, AuthService s, CancellationToken ct) => Results.Ok(await s.RefreshAsync(req, ct)))
            .RequireRateLimiting("refresh"); // instead of the group's limit
        g.MapPost("/logout", async (RefreshRequest req, AuthService s, CancellationToken ct) => { await s.LogoutAsync(req, ct); return Results.NoContent(); });
        g.MapPost("/forgot-password", async (ForgotPasswordRequest req, AuthService s, CancellationToken ct) => { await s.ForgotPasswordAsync(req, ct); return Results.NoContent(); });
        g.MapPost("/reset-password", async (ResetPasswordRequest req, AuthService s, CancellationToken ct) => { await s.ResetPasswordAsync(req, ct); return Results.NoContent(); });

        var me = app.MapGroup("/v1/me").RequireAuthorization();
        me.MapGet("", async (HttpContext http, AuthService s, CancellationToken ct) => Results.Ok(await s.GetProfileAsync(http.User.UserId(), ct)));
        me.MapPatch("", async (UpdateProfileRequest req, HttpContext http, AuthService s, CancellationToken ct) => Results.Ok(await s.UpdateProfileAsync(http.User.UserId(), req, ct)));
        me.MapPost("/confirm-email", async (ConfirmEmailRequest req, HttpContext http, AuthService s, CancellationToken ct) => Results.Ok(await s.ConfirmEmailAsync(http.User.UserId(), req, ct)))
            .RequireRateLimiting("auth");
        me.MapPost("/resend-confirmation", async (HttpContext http, AuthService s, CancellationToken ct) => { await s.ResendConfirmationAsync(http.User.UserId(), ct); return Results.NoContent(); })
            .RequireRateLimiting("auth");
    }
}
