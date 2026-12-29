namespace RouteOptimizer.Tests;

using System.Net;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Transfers;
using RouteOptimizer.Infrastructure.Billing;
using RouteOptimizer.Infrastructure.Email;
using Xunit;

public class BillingTests
{
    [Fact]
    public void Parses_play_subscription_in_trial()
    {
        var json = """
        {"subscriptionState":"SUBSCRIPTION_STATE_ACTIVE","acknowledgementState":"ACKNOWLEDGEMENT_STATE_PENDING",
         "externalAccountIdentifiers":{"obfuscatedExternalAccountId":"abc"},
         "lineItems":[{"productId":"standard_monthly","expiryTime":"2027-01-04T10:00:00Z","autoRenewingPlan":{"autoRenewEnabled":true},"offerPhase":{"freeTrial":{}}}]}
        """;
        var s = GooglePlayClient.Parse(JsonDocument.Parse(json).RootElement);
        Assert.Equal("standard_monthly", s.ProductId);
        Assert.True(s.InTrial);
        Assert.True(s.AutoRenewing);
        Assert.False(s.Acknowledged);
        Assert.Equal("abc", s.ObfuscatedAccountId);
        Assert.Equal(new DateTimeOffset(2027, 1, 4, 10, 0, 0, TimeSpan.Zero), s.ExpiresAt);
    }

    [Fact]
    public void Transfer_codes_are_readable_and_normalised()
    {
        var c = TransferService.NewCode();
        Assert.Equal(8, c.Length);
        Assert.DoesNotContain(c, ch => "01ILO".Contains(ch));
        Assert.Equal("ABCD2345", TransferService.Normalize("abcd-2345 "));
    }

    /// <summary>Stands in for Google: hands out access tokens and knows no subscription.</summary>
    private sealed class FakeGoogle : HttpMessageHandler
    {
        public int TokensIssued;

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
        {
            if (request.RequestUri!.Host != "oauth2.googleapis.com") return Task.FromResult(new HttpResponseMessage(HttpStatusCode.NotFound));
            TokensIssued++;
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = JsonContent.Create(new { access_token = "t", expires_in = 3600 }) });
        }
    }

    [Fact]
    public async Task Google_access_token_is_reused_by_the_next_client()
    {
        var file = Path.GetTempFileName();
        try
        {
            using var rsa = RSA.Create(2048);
            await File.WriteAllTextAsync(file, JsonSerializer.Serialize(new { client_email = "play@example.com", private_key = rsa.ExportPkcs8PrivateKeyPem() }));
            var google = new FakeGoogle();
            var token = new GooglePlayToken();
            for (var i = 0; i < 3; i++)
            {
                var client = new GooglePlayClient(new HttpClient(google), Options.Create(new GooglePlayOptions { ServiceAccountFile = file }), new SystemClock(), token);
                Assert.Null(await client.GetSubscriptionAsync("unknown", CancellationToken.None));
            }
            Assert.Equal(1, google.TokensIssued);
        }
        finally { File.Delete(file); }
    }
}
