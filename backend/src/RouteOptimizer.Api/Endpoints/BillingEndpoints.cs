namespace RouteOptimizer.Api.Endpoints;

using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Options;
using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Billing;
using RouteOptimizer.Application.Transfers;
using RouteOptimizer.Infrastructure.Billing;

public static class BillingEndpoints
{
    public static void MapBilling(this IEndpointRouteBuilder app)
    {
        var g = app.MapGroup("/v1/billing");
        g.MapGet("/status", async (HttpContext http, PlanService plans, CancellationToken ct) =>
            Results.Ok(new { status = await plans.StatusAsync(http.User.UserId(), ct), accountTag = BillingService.AccountTag(http.User.UserId()) }))
            .RequireAuthorization();
        g.MapPost("/google", async (GooglePurchaseRequest req, HttpContext http, BillingService billing, CancellationToken ct) =>
            Results.Ok(await billing.VerifyGoogleAsync(http.User.UserId(), req, ct))).RequireAuthorization().RequireRateLimiting("optimize");

        // Google Play real-time developer notifications, pushed by Cloud Pub/Sub to /v1/billing/google/notify?secret=...
        g.MapPost("/google/notify", async (HttpRequest req, string? secret, IOptions<GooglePlayOptions> o, BillingService billing, ILoggerFactory lf, CancellationToken ct) =>
        {
            var expected = o.Value.NotificationSecret;
            if (string.IsNullOrEmpty(expected) || secret is null ||
                !System.Security.Cryptography.CryptographicOperations.FixedTimeEquals(Encoding.UTF8.GetBytes(secret), Encoding.UTF8.GetBytes(expected)))
                return Results.Unauthorized();
            try
            {
                using var body = await JsonDocument.ParseAsync(req.Body, cancellationToken: ct);
                var data = body.RootElement.GetProperty("message").GetProperty("data").GetString()!;
                using var n = JsonDocument.Parse(Convert.FromBase64String(data));
                if (n.RootElement.TryGetProperty("subscriptionNotification", out var sn))
                    await billing.RefreshFromStoreAsync(sn.GetProperty("purchaseToken").GetString()!, ct);
            }
            catch (Exception e) when (e is JsonException or FormatException or KeyNotFoundException or InvalidOperationException)
            {
                lf.CreateLogger("Billing").LogWarning("Unreadable Play notification ignored");
            }
            return Results.Ok(); // 2xx so Pub/Sub does not retry a message we cannot use
        });
    }

    public static void MapTransfers(this IEndpointRouteBuilder app)
    {
        var g = app.MapGroup("/v1/transfers").RequireAuthorization();
        g.MapPost("", async (CreateTransferRequest req, HttpContext http, TransferService t, CancellationToken ct) =>
            Results.Ok(await t.CreateAsync(http.User.UserId(), req, ct)));
        g.MapGet("/{code}", async (string code, HttpContext http, TransferService t, CancellationToken ct) =>
            Results.Ok(await t.PreviewAsync(http.User.UserId(), code, ct))).RequireRateLimiting("geocode");
        g.MapPost("/{code}/accept", async (string code, AcceptTransferRequest req, HttpContext http, TransferService t, CancellationToken ct) =>
            Results.Ok(await t.AcceptAsync(http.User.UserId(), code, req, ct))).RequireRateLimiting("geocode");

        // The link in a shared message. Opens the app if installed (Android intent), otherwise shows the code.
        app.MapGet("/t/{code}", (string code) =>
        {
            var c = TransferService.Normalize(code);
            if (c.Length is < 6 or > 12) return Results.NotFound();
            var html = $$"""
                <!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1"><title>Stops for you</title>
                <style>body{font-family:system-ui,sans-serif;max-width:28rem;margin:3rem auto;padding:0 1rem;text-align:center}code{font-size:2rem;letter-spacing:.2rem}</style></head>
                <body><h1>Stops for you</h1><p>Open Route Optimizer and tap <b>Receive stops</b>, then enter this code:</p><p><code>{{c}}</code></p>
                <p><a href="intent://transfer/{{c}}#Intent;scheme=routeoptimizer;package=com.routeoptimizer.route_optimizer;end">Open in the app</a></p></body></html>
                """;
            return Results.Content(html, "text/html; charset=utf-8");
        });
    }
}
