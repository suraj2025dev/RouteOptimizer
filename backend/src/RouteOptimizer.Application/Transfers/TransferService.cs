namespace RouteOptimizer.Application.Transfers;

using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Sync;
using RouteOptimizer.Domain.Addresses;
using RouteOptimizer.Domain.Entities;

public sealed record CreateTransferRequest(List<Guid> StopIds, string? Note);
public sealed record TransferCreated(string Code, DateTimeOffset ExpiresAt, int Count);
public sealed record TransferPreview(string Code, string FromName, int Count, string Note, DateTimeOffset ExpiresAt, List<string> Addresses);
public sealed record AcceptTransferRequest(Guid? RouteId, string? RouteName, string? RouteDate);
public sealed record TransferAccepted(Guid RouteId, int Count);

/// <summary>The details of a stop that travel with a transfer. Status, proof and plan data stay behind.</summary>
public sealed record StopCopy(
    Address Address, double? Lat, double? Lng, string LocationStatus, string RecipientName, string Phone, string Notes,
    string AccessCode, string ReferenceNumber, string OrderPin, int? DwellSeconds, List<string> TimeWindows,
    string PackageLongitudinal, string PackageSide, string PackageLevel, string PackageSize, int PackageCount);

/// <summary>
/// Driver-to-driver offloading. The sender's pending stops are copied into a one-time code (shown as a QR code or
/// sent as a link). When the receiver accepts, copies are added to one of their routes and the sender's originals
/// are removed, so a parcel is never on two routes. Stops the sender has delivered, deleted or handed to someone else
/// in the meantime are left out. A code works once and for 48 hours.
/// </summary>
public sealed class TransferService(IAppDb db, IClock clock, IStopQuota quota)
{
    public const int MaxStops = 500;
    public static readonly TimeSpan Lifetime = TimeSpan.FromHours(48);
    // No 0/O, 1/I/L: easy to read out over the phone.
    private const string Alphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public static string NewCode() => string.Concat(Enumerable.Range(0, 8).Select(_ => Alphabet[RandomNumberGenerator.GetInt32(Alphabet.Length)]));

    public static string Normalize(string code) => new string(code.ToUpperInvariant().Where(char.IsLetterOrDigit).ToArray());

    public async Task<TransferCreated> CreateAsync(Guid userId, CreateTransferRequest req, CancellationToken ct)
    {
        await quota.RequireTransfersAsync(userId, ct);
        var ids = (req.StopIds ?? []).Distinct().ToList();
        if (ids.Count == 0) throw AppError.Validation("Choose at least one stop.");
        if (ids.Count > MaxStops) throw AppError.Validation($"At most {MaxStops} stops per transfer.");
        var stops = await db.Stops.AsNoTracking().Where(s => ids.Contains(s.Id) && s.UserId == userId && !s.Deleted).ToListAsync(ct);
        if (stops.Count != ids.Count) throw AppError.Validation("Some of these stops no longer exist. Sync and try again.");
        if (stops.Any(s => s.Status != StopStatuses.Pending)) throw AppError.Validation("Only stops not yet delivered can be transferred.");
        var recent = await db.Transfers.CountAsync(t => t.FromUserId == userId && t.CreatedAt > clock.Now.AddHours(-1), ct);
        if (recent >= 30) throw new AppError("rate_limited", "Too many transfers in the last hour.", 429);

        var order = ids.Select((id, i) => (id, i)).ToDictionary(x => x.id, x => x.i);
        var copies = stops.OrderBy(s => order[s.Id]).Select(s => new StopCopy(
            s.Address, s.Lat, s.Lng, s.LocationStatus, s.RecipientName, s.Phone, s.Notes, s.AccessCode, s.ReferenceNumber, s.OrderPin,
            s.DwellSeconds, s.TimeWindows, s.PackageLongitudinal, s.PackageSide, s.PackageLevel, s.PackageSize, s.PackageCount)).ToList();
        var t = new Transfer
        {
            Id = Guid.NewGuid(), Code = NewCode(), FromUserId = userId, StopIds = ids, Payload = JsonSerializer.Serialize(copies, Json),
            Note = (req.Note ?? "").Trim() is var n && n.Length > 200 ? n[..200] : (req.Note ?? "").Trim(),
            CreatedAt = clock.Now, ExpiresAt = clock.Now + Lifetime,
        };
        db.Transfers.Add(t);
        await db.SaveChangesAsync(ct);
        return new TransferCreated(t.Code, t.ExpiresAt, ids.Count);
    }

    private async Task<Transfer> OpenAsync(Guid userId, string code, CancellationToken ct)
    {
        var c = Normalize(code);
        var t = await db.Transfers.AsNoTracking().FirstOrDefaultAsync(x => x.Code == c, ct);
        if (t is null) throw AppError.NotFound("No transfer with this code. Check the code with the other driver.");
        if (t.AcceptedBy is not null) throw AppError.Conflict("transfer_used", "These stops were already received.");
        if (t.ExpiresAt < clock.Now) throw AppError.Conflict("transfer_expired", "This code has expired. Ask the other driver for a new one.");
        if (t.FromUserId == userId) throw AppError.Validation("This is your own transfer. Give the code to the other driver.");
        return t;
    }

    /// <summary>The sender's stops of this transfer that can still change hands, each with its copy, in the sender's order.</summary>
    private async Task<List<(Stop Original, StopCopy Copy)>> AvailableAsync(Transfer t, CancellationToken ct)
    {
        var copies = JsonSerializer.Deserialize<List<StopCopy>>(t.Payload, Json)!; // same order as StopIds
        var originals = await db.Stops.Where(s => t.StopIds.Contains(s.Id) && s.UserId == t.FromUserId && !s.Deleted && s.Status == StopStatuses.Pending)
            .ToDictionaryAsync(s => s.Id, ct);
        var available = t.StopIds.Zip(copies).Where(x => originals.ContainsKey(x.First)).Select(x => (originals[x.First], x.Second)).ToList();
        if (available.Count == 0) throw AppError.Conflict("transfer_gone", "These stops were already delivered, deleted or given to another driver.");
        return available;
    }

    public async Task<TransferPreview> PreviewAsync(Guid userId, string code, CancellationToken ct)
    {
        var t = await OpenAsync(userId, code, ct);
        var from = await db.Users.AsNoTracking().Where(u => u.Id == t.FromUserId).Select(u => u.DisplayName).FirstOrDefaultAsync(ct);
        var copies = (await AvailableAsync(t, ct)).Select(x => x.Copy).ToList();
        return new TransferPreview(t.Code, string.IsNullOrWhiteSpace(from) ? "Another driver" : from, copies.Count, t.Note, t.ExpiresAt,
            copies.Take(50).Select(c => AddressFormatter.SingleLine(c.Address)).ToList());
    }

    public async Task<TransferAccepted> AcceptAsync(Guid userId, string code, AcceptTransferRequest req, CancellationToken ct)
    {
        var t = await OpenAsync(userId, code, ct);
        var now = clock.Now;

        return await db.InUsersWriteAsync([userId, t.FromUserId], async () =>
        {
            var available = await AvailableAsync(t, ct);
            Route route;
            if (req.RouteId is Guid rid)
            {
                route = await db.Routes.FirstOrDefaultAsync(r => r.Id == rid, ct) ?? throw AppError.NotFound("Route not found.");
                if (route.UserId != userId || route.Deleted) throw AppError.NotFound("Route not found.");
            }
            else
            {
                var date = DateOnly.TryParse(req.RouteDate, out var d) ? d : DateOnly.FromDateTime(now.UtcDateTime);
                var name = string.IsNullOrWhiteSpace(req.RouteName) ? "Received stops" : req.RouteName.Trim();
                route = new Route { Id = Guid.NewGuid(), UserId = userId, Name = name.Length > 80 ? name[..80] : name, RouteDate = date, CreatedAt = now, UpdatedAt = now };
                db.Routes.Add(route);
            }
            var existing = await db.Stops.Where(s => s.RouteId == route.Id && !s.Deleted).Select(s => (int?)s.Sequence).ToListAsync(ct);
            if (existing.Count + available.Count > SyncService.MaxStopsPerRoute) throw AppError.Validation("That route would have too many stops.");
            await quota.RequireRoomAsync(userId, existing.Count, available.Count, ct);

            // Claim the code; a second phone accepting at the same moment gets 0 rows and stops here.
            var claimed = await db.Transfers.Where(x => x.Id == t.Id && x.AcceptedBy == null)
                .ExecuteUpdateAsync(u => u.SetProperty(x => x.AcceptedBy, userId).SetProperty(x => x.AcceptedAt, now).SetProperty(x => x.AcceptedRouteId, route.Id), ct);
            if (claimed == 0) throw AppError.Conflict("transfer_used", "These stops were already received.");

            var seq = (existing.Max() ?? -1) + 1;
            foreach (var (original, c) in available)
            {
                (original.Deleted, original.UpdatedAt) = (true, now); // it leaves the sender's route
                db.Stops.Add(new Stop
                {
                    Id = Guid.NewGuid(), UserId = userId, RouteId = route.Id, Sequence = seq++, Address = c.Address, Lat = c.Lat, Lng = c.Lng,
                    LocationStatus = c.LocationStatus, RecipientName = c.RecipientName, Phone = c.Phone, Notes = c.Notes, AccessCode = c.AccessCode,
                    ReferenceNumber = c.ReferenceNumber, OrderPin = c.OrderPin, DwellSeconds = c.DwellSeconds, TimeWindows = c.TimeWindows,
                    PackageLongitudinal = c.PackageLongitudinal, PackageSide = c.PackageSide, PackageLevel = c.PackageLevel, PackageSize = c.PackageSize,
                    PackageCount = c.PackageCount, CreatedAt = now, UpdatedAt = now,
                });
            }
            if (route.OrderMode == "optimized") { route.OrderMode = "manual"; route.UpdatedAt = now; }
            return new TransferAccepted(route.Id, available.Count);
        }, ct);
    }
}

/// <summary>Plan limits (milestone 3, step 9). Throws <see cref="AppError"/> with code plan_required when over.</summary>
public interface IStopQuota
{
    Task RequireTransfersAsync(Guid userId, CancellationToken ct);
    Task RequireRoomAsync(Guid userId, int stopsOnRoute, int adding, CancellationToken ct);
    /// <summary>Stops allowed per route, or null for no limit.</summary>
    Task<int?> StopLimitAsync(Guid userId, CancellationToken ct);
}
