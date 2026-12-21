namespace RouteOptimizer.Domain.Entities;

/// <summary>A store subscription. The server re-checks it with the store; the phone's word alone never unlocks a plan.</summary>
public class Subscription
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string Store { get; set; } = "google_play";
    public string ProductId { get; set; } = "";
    public string Plan { get; set; } = Plans.Lite;
    public string PurchaseToken { get; set; } = "";
    /// <summary>Google's subscription state, e.g. SUBSCRIPTION_STATE_ACTIVE.</summary>
    public string State { get; set; } = "";
    public DateTimeOffset ExpiresAt { get; set; }
    public bool InTrial { get; set; }
    public bool AutoRenewing { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset UpdatedAt { get; set; }
}

public static class Plans
{
    public const string Free = "free";
    public const string Lite = "lite";
    public const string Standard = "standard";
    public static int Rank(string plan) => plan switch { Standard => 2, Lite => 1, _ => 0 };
}
