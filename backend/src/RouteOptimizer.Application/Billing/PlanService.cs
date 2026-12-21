namespace RouteOptimizer.Application.Billing;

using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Transfers;
using RouteOptimizer.Domain.Entities;

public sealed class PlanLimitOptions
{
    /// <summary>Stops per route on the free plan.</summary>
    public int FreeStopsPerRoute { get; set; } = 10;
    /// <summary>Phones signed in at once. Signing in on one more signs out the phone used least recently.</summary>
    public int FreeDevices { get; set; } = 1;
    public int LiteDevices { get; set; } = 1;
    public int StandardDevices { get; set; } = 3;
    /// <summary>Product ids in Google Play Console → plan.</summary>
    public Dictionary<string, string> Products { get; set; } = new() { ["lite_monthly"] = Plans.Lite, ["standard_monthly"] = Plans.Standard };
}

public sealed record PlanStatus(string Plan, DateTimeOffset? ExpiresAt, bool InTrial, bool AutoRenewing, int? StopsPerRoute, int Devices, bool CanTransfer);

/// <summary>
/// Plans: Free (10 stops per route, one phone), Lite (no stop limit, one phone), Standard (Lite + transfer stops to
/// other drivers + up to 3 phones). The 14-day free trial is a Google Play offer on each subscription, so during the
/// trial the driver already has the plan they chose.
/// </summary>
public sealed class PlanService(IAppDb db, IClock clock, IOptions<PlanLimitOptions> options) : IStopQuota
{
    private readonly PlanLimitOptions _o = options.Value;

    public async Task<PlanStatus> StatusAsync(Guid userId, CancellationToken ct)
    {
        var now = clock.Now;
        var subs = await db.Subscriptions.AsNoTracking().Where(s => s.UserId == userId && s.ExpiresAt > now).ToListAsync(ct);
        var best = subs.OrderByDescending(s => Plans.Rank(s.Plan)).ThenByDescending(s => s.ExpiresAt).FirstOrDefault();
        var plan = best?.Plan ?? Plans.Free;
        return new PlanStatus(plan, best?.ExpiresAt, best?.InTrial ?? false, best?.AutoRenewing ?? false,
            plan == Plans.Free ? _o.FreeStopsPerRoute : null, DevicesFor(plan), plan == Plans.Standard);
    }

    public int DevicesFor(string plan) => plan switch { Plans.Standard => _o.StandardDevices, Plans.Lite => _o.LiteDevices, _ => _o.FreeDevices };

    public async Task RequireTransfersAsync(Guid userId, CancellationToken ct)
    {
        if (!(await StatusAsync(userId, ct)).CanTransfer)
            throw new AppError("plan_required", "Sending stops to another driver needs the Standard plan.", 402);
    }

    public async Task RequireRoomAsync(Guid userId, int stopsOnRoute, int adding, CancellationToken ct)
    {
        var limit = (await StatusAsync(userId, ct)).StopsPerRoute;
        if (limit is int l && stopsOnRoute + adding > l)
            throw new AppError("plan_limit", $"The free plan allows {l} stops per route. Upgrade to Lite or Standard for unlimited stops.", 402);
    }

    /// <summary>For sync: null when unlimited.</summary>
    public async Task<int?> StopLimitAsync(Guid userId, CancellationToken ct) => (await StatusAsync(userId, ct)).StopsPerRoute;
}
