namespace RouteOptimizer.Api.Endpoints;

using System.Net;
using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Auth;
using RouteOptimizer.Application.Common;

/// <summary>
/// Account deletion (in the app and on the web, both required by Google Play) and the privacy policy page.
/// The contact line on the pages comes from Legal:ContactEmail and Legal:Operator.
/// </summary>
public static class AccountEndpoints
{
    public static void MapAccount(this IEndpointRouteBuilder app)
    {
        app.MapPost("/v1/me/delete", async (DeleteAccountRequest req, HttpContext http, AccountService s, CancellationToken ct) =>
        {
            await s.DeleteAsync(http.User.UserId(), req.Password, ct);
            return Results.NoContent();
        }).RequireAuthorization().RequireRateLimiting("auth");

        app.MapGet("/privacy", (IConfiguration cfg) => Html("Privacy policy", PrivacyBody(cfg)));

        app.MapGet("/delete-account", (IConfiguration cfg) => Html("Delete your account", DeleteForm(cfg, null)));

        app.MapPost("/delete-account", async (HttpRequest request, AccountService s, IConfiguration cfg, CancellationToken ct) =>
        {
            var form = await request.ReadFormAsync(ct);
            if (form["confirm"] != "yes")
                return Html("Delete your account", DeleteForm(cfg, "Tick the box to confirm."), 400);
            try
            {
                await s.DeleteByCredentialsAsync(form["email"], form["password"], ct);
            }
            catch (AppError e) when (e.Status == 401)
            {
                return Html("Delete your account", DeleteForm(cfg, "E-mail or password is wrong."), 401);
            }
            return Html("Account deleted", "<h1>Account deleted</h1><p>Your account and all its routes, stops, recordings and delivery proof have been deleted.</p>" +
                "<p>If you had a subscription, cancel it in Google Play (Play Store &rarr; Payments &amp; subscriptions) so you are not charged again.</p>");
        }).RequireRateLimiting("auth");
    }

    private static IResult Html(string title, string body, int status = 200) => Results.Content(
        $$"""
        <!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
        <title>{{WebUtility.HtmlEncode(title)}} - Route Optimizer</title>
        <style>body{font-family:system-ui,sans-serif;max-width:40rem;margin:2rem auto;padding:0 1rem;line-height:1.5}
        label{display:block;margin:.8rem 0 .2rem}input[type=email],input[type=password]{width:100%;padding:.5rem;font-size:1rem}
        button{margin-top:1rem;padding:.6rem 1.2rem;font-size:1rem;background:#b3261e;color:#fff;border:0;border-radius:6px}.err{color:#b3261e}</style></head>
        <body>{{body}}</body></html>
        """, "text/html; charset=utf-8", statusCode: status);

    private static string Contact(IConfiguration cfg)
    {
        var mail = cfg["Legal:ContactEmail"];
        return string.IsNullOrWhiteSpace(mail) ? "" :
            $"<p>Questions: <a href=\"mailto:{WebUtility.HtmlEncode(mail)}\">{WebUtility.HtmlEncode(mail)}</a></p>";
    }

    private static string DeleteForm(IConfiguration cfg, string? error) => $"""
        <h1>Delete your Route Optimizer account</h1>
        <p>You can also do this in the app: <b>Settings &rarr; Delete account</b>.</p>
        <p>Deleting removes your account and everything in it at once: routes, stops, notes, voice recordings, delivery photos and signatures.
        It cannot be undone. Server logs that may hold your account id are kept for up to 30 days.</p>
        <p>Deleting does not cancel a Google Play subscription. Cancel it in Play Store &rarr; Payments &amp; subscriptions.</p>
        {(error is null ? "" : $"<p class=\"err\">{WebUtility.HtmlEncode(error)}</p>")}
        <form method="post" action="/delete-account">
          <label for="email">E-mail</label><input id="email" name="email" type="email" required autocomplete="username">
          <label for="password">Password</label><input id="password" name="password" type="password" required autocomplete="current-password">
          <label><input type="checkbox" name="confirm" value="yes" required> I understand this deletes everything and cannot be undone.</label>
          <button type="submit">Delete my account</button>
        </form>
        <p>Forgot your password? Reset it in the app first.</p>
        {Contact(cfg)}
        """;

    private static string PrivacyBody(IConfiguration cfg)
    {
        var op = WebUtility.HtmlEncode(cfg["Legal:Operator"] is { Length: > 0 } o ? o : "the operator of Route Optimizer");
        return $"""
        <h1>Route Optimizer privacy policy</h1>
        <p>Route Optimizer is run by {op}. This page says what the app collects, why, and what you can do about it.</p>
        <h2>What we collect</h2>
        <ul>
          <li><b>Account:</b> your e-mail address, name, country and password (stored only as a salted hash).</li>
          <li><b>Your routes:</b> the stops you add (addresses, recipient names, phone numbers and notes you type), their order and status.</li>
          <li><b>Location:</b> while you plan or drive, your phone's location is used on the phone to start routes and navigate.
              When you mark a stop delivered or failed, that position and time are saved with the stop. Location is not collected in the background.</li>
          <li><b>Delivery proof:</b> photos, signatures and the name of the person who signed, when you take them.</li>
          <li><b>Voice:</b> recordings you make to add stops, and their text.</li>
          <li><b>Purchases:</b> the Google Play purchase token and plan. We never see your card details.</li>
          <li><b>Crash reports:</b> when the app fails, the error, where in the app it happened, the app version and the Android version. Kept 90 days, on our server only.</li>
        </ul>
        <h2>How it is used</h2>
        <p>Only to run the app: syncing your routes between your phones, finding addresses, working out the best order and directions,
        turning recordings into text, sending stops you choose to another driver, and checking your plan. No ads, no selling, no profiling.</p>
        <h2>Who else sees it</h2>
        <p>Address search, road times, directions and voice-to-text run on our own server, not third-party services.
        Map images are loaded from OpenFreeMap, which sees your IP address and the map area shown. Google Play handles payments.
        A driver you send stops to receives those stops.</p>
        <h2>Security and storage</h2>
        <p>Data travels over HTTPS and is stored on our server in Nepal or with our hosting provider. Sign-in uses short-lived tokens.</p>
        <h2>Keeping and deleting</h2>
        <p>We keep your data while you have an account. Delete it any time in the app (Settings &rarr; Delete account) or at
        <a href="/delete-account">/delete-account</a>; everything is removed at once. Server logs (which hold no addresses) are kept up to 30 days.</p>
        <h2>Children</h2><p>The app is for working drivers and not meant for children under 13.</p>
        <h2>Changes</h2><p>If this policy changes, the app will tell you.</p>
        {Contact(cfg)}
        <p>Last updated: 22 December 2026.</p>
        """;
    }
}
