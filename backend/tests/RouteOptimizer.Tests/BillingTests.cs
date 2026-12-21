namespace RouteOptimizer.Tests;

using System.Text.Json;
using RouteOptimizer.Application.Transfers;
using RouteOptimizer.Infrastructure.Billing;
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
}
