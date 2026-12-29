namespace RouteOptimizer.Infrastructure.Billing;

using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Billing;
using RouteOptimizer.Application.Common;

public sealed class GooglePlayOptions
{
    /// <summary>The app's package name, e.g. com.nephoenix.routeoptimizer.</summary>
    public string PackageName { get; set; } = "com.nephoenix.routeoptimizer";
    /// <summary>Path to the Google Cloud service-account JSON key that has access in Play Console (View financial data, Manage orders).</summary>
    public string? ServiceAccountFile { get; set; }
    /// <summary>Development only: purchase tokens "test:lite[:id]" / "test:standard[:id]" are accepted without Google.</summary>
    public bool AllowTestTokens { get; set; }
    /// <summary>Secret expected as ?secret= on the Pub/Sub push URL for real-time notifications.</summary>
    public string? NotificationSecret { get; set; }
}

/// <summary>The access token shared by all clients: a client is created for each request, a token lasts an hour.</summary>
public sealed class GooglePlayToken
{
    internal readonly SemaphoreSlim Lock = new(1, 1);
    internal string? Value;
    internal DateTimeOffset Expires;
}

/// <summary>Google Play Developer API (subscriptionsv2) with a service-account token signed here (no Google SDK needed).</summary>
public sealed class GooglePlayClient(HttpClient http, IOptions<GooglePlayOptions> options, IClock clock, GooglePlayToken token) : IGooglePlayClient
{
    private readonly GooglePlayOptions _o = options.Value;

    public bool Configured => _o.AllowTestTokens || (!string.IsNullOrWhiteSpace(_o.ServiceAccountFile) && File.Exists(_o.ServiceAccountFile) && new FileInfo(_o.ServiceAccountFile).Length > 0);

    public async Task<StoreSubscription?> GetSubscriptionAsync(string purchaseToken, CancellationToken ct)
    {
        if (_o.AllowTestTokens && purchaseToken.StartsWith("test:", StringComparison.Ordinal))
        {
            // test:<plan> or test:<plan>:<anything unique>
            var plan = purchaseToken[5..].Split(':')[0];
            return plan is "lite" or "standard"
                ? new StoreSubscription($"{plan}_monthly", "SUBSCRIPTION_STATE_ACTIVE", clock.Now.AddDays(14), true, true, true, null)
                : null;
        }
        var url = $"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{Uri.EscapeDataString(_o.PackageName)}/purchases/subscriptionsv2/tokens/{Uri.EscapeDataString(purchaseToken)}";
        using var req = new HttpRequestMessage(HttpMethod.Get, url);
        req.Headers.Authorization = new("Bearer", await AccessTokenAsync(ct));
        using var res = await http.SendAsync(req, ct);
        if (res.StatusCode is System.Net.HttpStatusCode.NotFound or System.Net.HttpStatusCode.BadRequest or System.Net.HttpStatusCode.Gone) return null;
        res.EnsureSuccessStatusCode();
        using var doc = await res.Content.ReadFromJsonAsync<JsonDocument>(ct) ?? throw new JsonException("empty");
        return Parse(doc.RootElement);
    }

    internal static StoreSubscription Parse(JsonElement r)
    {
        var items = r.GetProperty("lineItems").EnumerateArray().ToList();
        var latest = items.OrderByDescending(i => DateTimeOffset.Parse(i.GetProperty("expiryTime").GetString()!)).First();
        var trial = latest.TryGetProperty("offerPhase", out var phase) && phase.TryGetProperty("freeTrial", out _);
        var renew = latest.TryGetProperty("autoRenewingPlan", out var ar) && ar.TryGetProperty("autoRenewEnabled", out var en) && en.GetBoolean();
        string? account = r.TryGetProperty("externalAccountIdentifiers", out var ext) && ext.TryGetProperty("obfuscatedExternalAccountId", out var a) ? a.GetString() : null;
        return new StoreSubscription(
            latest.GetProperty("productId").GetString()!,
            r.GetProperty("subscriptionState").GetString()!,
            DateTimeOffset.Parse(latest.GetProperty("expiryTime").GetString()!),
            trial, renew,
            r.TryGetProperty("acknowledgementState", out var ack) && ack.GetString() == "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
            account);
    }

    public async Task AcknowledgeAsync(string productId, string purchaseToken, CancellationToken ct)
    {
        if (purchaseToken.StartsWith("test:", StringComparison.Ordinal)) return;
        var url = $"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{Uri.EscapeDataString(_o.PackageName)}/purchases/subscriptions/{Uri.EscapeDataString(productId)}/tokens/{Uri.EscapeDataString(purchaseToken)}:acknowledge";
        using var req = new HttpRequestMessage(HttpMethod.Post, url) { Content = JsonContent.Create(new { }) };
        req.Headers.Authorization = new("Bearer", await AccessTokenAsync(ct));
        // The app also acknowledges (completePurchase); whichever is second gets an error, which is fine. An
        // unacknowledged purchase is refunded by Google after 3 days, and the next verify tries again.
        using var res = await http.SendAsync(req, ct);
    }

    private async Task<string> AccessTokenAsync(CancellationToken ct)
    {
        await token.Lock.WaitAsync(ct);
        try
        {
            if (token.Value is not null && token.Expires > clock.Now.AddMinutes(5)) return token.Value;
            using var key = JsonDocument.Parse(await File.ReadAllTextAsync(_o.ServiceAccountFile!, ct));
            var email = key.RootElement.GetProperty("client_email").GetString()!;
            var pem = key.RootElement.GetProperty("private_key").GetString()!;
            var tokenUri = key.RootElement.TryGetProperty("token_uri", out var tu) ? tu.GetString()! : "https://oauth2.googleapis.com/token";
            var now = clock.Now.ToUnixTimeSeconds();
            static string B64(byte[] b) => Convert.ToBase64String(b).TrimEnd('=').Replace('+', '-').Replace('/', '_');
            var header = B64(JsonSerializer.SerializeToUtf8Bytes(new { alg = "RS256", typ = "JWT" }));
            var claims = B64(JsonSerializer.SerializeToUtf8Bytes(new { iss = email, scope = "https://www.googleapis.com/auth/androidpublisher", aud = tokenUri, iat = now, exp = now + 3600 }));
            using var rsa = RSA.Create();
            rsa.ImportFromPem(pem);
            var sig = B64(rsa.SignData(Encoding.ASCII.GetBytes($"{header}.{claims}"), HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1));
            using var res = await http.PostAsync(tokenUri, new FormUrlEncodedContent(new Dictionary<string, string>
            {
                ["grant_type"] = "urn:ietf:params:oauth:grant-type:jwt-bearer",
                ["assertion"] = $"{header}.{claims}.{sig}",
            }), ct);
            res.EnsureSuccessStatusCode();
            using var doc = await res.Content.ReadFromJsonAsync<JsonDocument>(ct) ?? throw new JsonException("empty");
            token.Value = doc.RootElement.GetProperty("access_token").GetString();
            token.Expires = clock.Now.AddSeconds(doc.RootElement.GetProperty("expires_in").GetInt32());
            return token.Value!;
        }
        finally { token.Lock.Release(); }
    }
}
