namespace RouteOptimizer.Application.Billing;

using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Domain.Entities;

/// <summary>What Google Play says about a purchase token.</summary>
public sealed record StoreSubscription(string ProductId, string State, DateTimeOffset ExpiresAt, bool InTrial, bool AutoRenewing, bool Acknowledged, string? ObfuscatedAccountId);

public interface IGooglePlayClient
{
    bool Configured { get; }
    /// <summary>Null when Google does not know the token.</summary>
    Task<StoreSubscription?> GetSubscriptionAsync(string purchaseToken, CancellationToken ct);
    Task AcknowledgeAsync(string productId, string purchaseToken, CancellationToken ct);
}

public sealed record GooglePurchaseRequest(string ProductId, string PurchaseToken);

public sealed class BillingService(IAppDb db, IClock clock, IGooglePlayClient google, PlanService plans, IOptions<PlanLimitOptions> options)
{
    /// <summary>The id the app passes to Google Play when buying, so a purchase is tied to this account.</summary>
    public static string AccountTag(Guid userId) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes("ro-account:" + userId))).ToLowerInvariant()[..40];

    /// <summary>Called by the app after a purchase (and on start, to restore). Checks the token with Google.</summary>
    public async Task<PlanStatus> VerifyGoogleAsync(Guid userId, GooglePurchaseRequest req, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(req.PurchaseToken) || req.PurchaseToken.Length > 4096) throw AppError.Validation("Missing purchase token.");
        if (!google.Configured) throw new AppError("billing_unavailable", "Purchases are not set up on the server yet.", 503);
        var sub = await google.GetSubscriptionAsync(req.PurchaseToken, ct) ?? throw AppError.Validation("Google Play does not know this purchase.");
        if (sub.ObfuscatedAccountId is not null && sub.ObfuscatedAccountId != AccountTag(userId))
            throw new AppError("purchase_other_account", "This purchase belongs to another Route Optimizer account.", 409);

        var existing = await db.Subscriptions.FirstOrDefaultAsync(s => s.PurchaseToken == req.PurchaseToken, ct);
        if (existing is not null && existing.UserId != userId)
            throw new AppError("purchase_other_account", "This purchase belongs to another Route Optimizer account.", 409);
        await SaveAsync(existing, userId, sub, req.PurchaseToken, ct);
        if (!sub.Acknowledged && sub.State is "SUBSCRIPTION_STATE_ACTIVE" or "SUBSCRIPTION_STATE_IN_GRACE_PERIOD")
            await google.AcknowledgeAsync(sub.ProductId, req.PurchaseToken, ct);
        return await plans.StatusAsync(userId, ct);
    }

    /// <summary>Google's real-time notification (renewed, cancelled, expired…): re-read the token and update the plan.</summary>
    public async Task RefreshFromStoreAsync(string purchaseToken, CancellationToken ct)
    {
        var existing = await db.Subscriptions.FirstOrDefaultAsync(s => s.PurchaseToken == purchaseToken, ct);
        if (existing is null || !google.Configured) return; // not seen from the app yet; it will verify on its own
        var sub = await google.GetSubscriptionAsync(purchaseToken, ct);
        if (sub is null) return;
        await SaveAsync(existing, existing.UserId, sub, purchaseToken, ct);
    }

    private async Task SaveAsync(Subscription? row, Guid userId, StoreSubscription sub, string token, CancellationToken ct)
    {
        var plan = options.Value.Products.TryGetValue(sub.ProductId, out var p) ? p : throw AppError.Validation("Unknown product.");
        var now = clock.Now;
        if (row is null)
        {
            row = new Subscription { Id = Guid.NewGuid(), UserId = userId, Store = "google_play", PurchaseToken = token, CreatedAt = now };
            db.Subscriptions.Add(row);
        }
        row.ProductId = sub.ProductId; row.Plan = plan; row.State = sub.State;
        // Only states that give access count; an expired, on-hold or paused subscription ends access now.
        row.ExpiresAt = sub.State is "SUBSCRIPTION_STATE_ACTIVE" or "SUBSCRIPTION_STATE_IN_GRACE_PERIOD" or "SUBSCRIPTION_STATE_CANCELED"
            ? sub.ExpiresAt : (sub.ExpiresAt < now ? sub.ExpiresAt : now);
        row.InTrial = sub.InTrial; row.AutoRenewing = sub.AutoRenewing; row.UpdatedAt = now;
        await db.SaveChangesAsync(ct);
    }
}
