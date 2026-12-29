namespace RouteOptimizer.Application.Sync;

using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Domain.Entities;
using F = FieldReaders;

/// <summary>
/// Offline sync. Phones upload a queue of patches (push) and download every row changed after their cursor (pull).
/// Rules: a patch only touches the fields it names, so two phones editing different fields of a stop both win;
/// for the same field the later upload wins; a delete always wins over a later edit; a retried upload of the same
/// mutation id is answered from the record of the first one and never applied twice.
/// </summary>
public sealed class SyncService(IAppDb db, IClock clock, RouteOptimizer.Application.Transfers.IStopQuota quota)
{
    public const int MaxMutationsPerPush = 500;
    public const int MaxPullPage = 1000;
    public const int MaxStopsPerRoute = 2000;

    public async Task<PushResponse> PushAsync(Guid userId, PushRequest req, CancellationToken ct)
    {
        var mutations = req.Mutations ?? [];
        if (mutations.Count > MaxMutationsPerPush) throw AppError.Validation($"At most {MaxMutationsPerPush} changes per upload.");

        var results = await db.InUserWriteAsync(userId, async () =>
        {
            var ids = mutations.Select(m => m.Id).ToList();
            var seen = await db.AppliedMutations.Where(a => a.UserId == userId && ids.Contains(a.Id)).ToDictionaryAsync(a => a.Id, ct);
            var output = new List<(MutationResult Result, SyncEntity? Entity)>();
            var now = clock.Now;
            var batchIds = new HashSet<Guid>();

            foreach (var m in mutations)
            {
                if (seen.TryGetValue(m.Id, out var prior))
                {
                    output.Add((new MutationResult(m.Id, prior.Status, prior.Error, null, prior.Version), null));
                    continue;
                }
                if (!batchIds.Add(m.Id)) continue;

                SyncEntity? touched = null;
                MutationResult result;
                try
                {
                    touched = await ApplyAsync(userId, m, now, ct);
                    // Saved one mutation at a time, so a rejected one can be thrown away without touching the others.
                    await db.SaveChangesAsync(ct);
                    result = new MutationResult(m.Id, MutationStatuses.Applied);
                }
                catch (FieldError fe)
                {
                    db.DiscardPendingChanges();
                    touched = null;
                    result = new MutationResult(m.Id, MutationStatuses.Rejected, fe.Code, fe.Message);
                }
                output.Add((result, touched));
            }

            var final = new List<MutationResult>();
            foreach (var (r, e) in output)
            {
                var withVersion = e is null ? r : r with { Version = e.Version };
                final.Add(withVersion);
                if (!seen.ContainsKey(r.Id))
                    db.AppliedMutations.Add(new AppliedMutation { Id = r.Id, UserId = userId, Status = r.Status, Error = r.Error, Version = withVersion.Version, AppliedAt = now });
            }
            return final;
        }, ct);

        var serverVersion = await CurrentVersionAsync(userId, ct);
        return new PushResponse(results, serverVersion);
    }

    public async Task<PullResponse> PullAsync(Guid userId, long since, int limit, CancellationToken ct)
    {
        limit = Math.Clamp(limit, 1, MaxPullPage);
        // One snapshot for all five queries. Without it, an upload committed between two of them could put its stops on
        // this page but not its route, and the cursor would then move past the route for good.
        var (types, routes, stops, templates, clips) = await db.InSnapshotAsync(async () =>
        {
            var t = await db.StopTypes.AsNoTracking().Where(x => x.UserId == userId && x.Version > since).OrderBy(x => x.Version).Take(limit + 1).ToListAsync(ct);
            var r = await db.Routes.AsNoTracking().Where(x => x.UserId == userId && x.Version > since).OrderBy(x => x.Version).Take(limit + 1).ToListAsync(ct);
            var s = await db.Stops.AsNoTracking().Where(x => x.UserId == userId && x.Version > since).OrderBy(x => x.Version).Take(limit + 1).ToListAsync(ct);
            var i = await db.ImportTemplates.AsNoTracking().Where(x => x.UserId == userId && x.Version > since).OrderBy(x => x.Version).Take(limit + 1).ToListAsync(ct);
            var c = await db.VoiceClips.AsNoTracking().Where(x => x.UserId == userId && x.Version > since).OrderBy(x => x.Version).Take(limit + 1).ToListAsync(ct);
            return (t, r, s, i, c);
        }, ct);

        // One sequence numbers all tables, so merging by version and cutting at `limit` gives a page with no gaps.
        var merged = types.Cast<SyncEntity>().Concat(routes).Concat(stops).Concat(templates).Concat(clips).OrderBy(x => x.Version).ToList();
        var page = merged.Take(limit).ToList();
        var hasMore = merged.Count > limit;
        var cursor = page.Count > 0 ? page[^1].Version : since;

        return new PullResponse(
            page.OfType<StopType>().Select(WireFormat.ToWire).ToList(),
            page.OfType<Route>().Select(WireFormat.ToWire).ToList(),
            page.OfType<Stop>().Select(WireFormat.ToWire).ToList(),
            page.OfType<ImportTemplate>().Select(WireFormat.ToWire).ToList(),
            page.OfType<VoiceClip>().Select(WireFormat.ToWire).ToList(),
            cursor, hasMore);
    }

    private async Task<long> CurrentVersionAsync(Guid userId, CancellationToken ct)
    {
        var a = await db.StopTypes.Where(x => x.UserId == userId).MaxAsync(x => (long?)x.Version, ct) ?? 0;
        var b = await db.Routes.Where(x => x.UserId == userId).MaxAsync(x => (long?)x.Version, ct) ?? 0;
        var c = await db.Stops.Where(x => x.UserId == userId).MaxAsync(x => (long?)x.Version, ct) ?? 0;
        var d = await db.ImportTemplates.Where(x => x.UserId == userId).MaxAsync(x => (long?)x.Version, ct) ?? 0;
        var e = await db.VoiceClips.Where(x => x.UserId == userId).MaxAsync(x => (long?)x.Version, ct) ?? 0;
        return new[] { a, b, c, d, e }.Max();
    }

    private Task<SyncEntity> ApplyAsync(Guid userId, MutationDto m, DateTimeOffset now, CancellationToken ct) => m.Entity switch
    {
        SyncEntities.StopType => ApplyStopTypeAsync(userId, m, now, ct),
        SyncEntities.Route => ApplyRouteAsync(userId, m, now, ct),
        SyncEntities.Stop => ApplyStopAsync(userId, m, now, ct),
        SyncEntities.ImportTemplate => ApplyImportTemplateAsync(userId, m, now, ct),
        SyncEntities.VoiceClip => ApplyVoiceClipAsync(userId, m, now, ct),
        _ => throw new FieldError("unknown_entity", $"Unknown entity '{m.Entity}'."),
    };

    private static void CheckOp(MutationDto m)
    {
        if (m.Op is not ("upsert" or "delete")) throw new FieldError("unknown_op", $"Unknown operation '{m.Op}'.");
        if (m.EntityId == Guid.Empty) throw new FieldError("invalid_id", "Missing id.");
    }

    /// <summary>Finds the row, checking it is the caller's. Returns null when it does not exist yet.</summary>
    private static async Task<T?> FindOwnedAsync<T>(DbSet<T> set, Guid userId, Guid id, CancellationToken ct) where T : SyncEntity
    {
        var row = set.Local.FirstOrDefault(x => x.Id == id) ?? await set.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (row is not null && row.UserId != userId) throw new FieldError("forbidden", "This item belongs to another account.");
        return row;
    }

    private static T Create<T>(DbSet<T> set, Guid userId, Guid id, DateTimeOffset now) where T : SyncEntity, new()
    {
        var row = new T { Id = id, UserId = userId, CreatedAt = now, UpdatedAt = now };
        set.Add(row);
        return row;
    }

    private static Dictionary<string, JsonElement> Fields(MutationDto m) => m.Fields ?? [];

    private static void RejectUnknown(Dictionary<string, JsonElement> fields, IEnumerable<string> known)
    {
        var unknown = fields.Keys.Except(known).ToList();
        if (unknown.Count > 0) throw new FieldError("unknown_field", $"Unknown field(s): {string.Join(", ", unknown)}.");
    }

    // ---------------- stop types ----------------

    private static readonly string[] StopTypeFields =
        ["name", "color", "defaultOrderPin", "defaultDwellSeconds", "defaultWindowStart", "defaultWindowEnd", "sortOrder"];

    private async Task<SyncEntity> ApplyStopTypeAsync(Guid userId, MutationDto m, DateTimeOffset now, CancellationToken ct)
    {
        CheckOp(m);
        var row = await FindOwnedAsync(db.StopTypes, userId, m.EntityId, ct);
        if (m.Op == "delete")
        {
            if (row is null) throw new FieldError("not_found", "Stop type not found.");
            if (row.BuiltIn) throw new FieldError("built_in", "Delivery and Pickup cannot be deleted.");
            if (!row.Deleted)
            {
                row.Deleted = true; row.UpdatedAt = now;
                // Stops of this type fall back to no type (the app shows them as Delivery).
                var stops = await db.Stops.Where(s => s.UserId == userId && s.StopTypeId == row.Id && !s.Deleted).ToListAsync(ct);
                foreach (var s in stops) { s.StopTypeId = null; s.UpdatedAt = now; }
            }
            return row;
        }

        var f = Fields(m);
        RejectUnknown(f, StopTypeFields);
        if (row is { Deleted: true }) throw new FieldError("deleted", "This stop type was deleted.");
        if (row is null)
        {
            if (!f.ContainsKey("name")) throw new FieldError("invalid_field", "name is required.");
            var count = await db.StopTypes.CountAsync(t => t.UserId == userId && !t.Deleted, ct);
            if (count >= 50) throw new FieldError("limit", "At most 50 stop types.");
            row = Create(db.StopTypes, userId, m.EntityId, now);
            row.Kind = StopKinds.Custom;
        }

        foreach (var (k, v) in f)
        {
            switch (k)
            {
                case "name": row.Name = F.Str(v, k, 40, required: true); break;
                case "color": row.Color = F.Color(v, k); break;
                case "defaultOrderPin": row.DefaultOrderPin = F.OneOf(v, k, OrderPins.All); break;
                case "defaultDwellSeconds": row.DefaultDwellSeconds = F.NullableInt(v, k, 0, 4 * 3600); break;
                case "defaultWindowStart": row.DefaultWindowStart = F.Time(v, k); break;
                case "defaultWindowEnd": row.DefaultWindowEnd = F.Time(v, k); break;
                case "sortOrder": row.SortOrder = F.Int(v, k, 0, 10_000); break;
            }
        }
        if ((row.DefaultWindowStart is null) != (row.DefaultWindowEnd is null))
            throw new FieldError("invalid_field", "A default window needs both a start and an end.");
        if (row.DefaultWindowStart is not null && string.CompareOrdinal(row.DefaultWindowStart, row.DefaultWindowEnd) >= 0)
            throw new FieldError("invalid_field", "The default window must end after it starts.");
        row.UpdatedAt = now;
        return row;
    }

    // ---------------- routes ----------------

    private static readonly string[] RouteFields =
        [
        "name", "routeDate", "status", "notes", "startMode", "startLat", "startLng", "startAddress", "endMode", "endLat", "endLng", "endAddress", "startTime",
        "breaks", "zones", "orderMode", "optimizedAt", "defaultDwellSeconds", "planMeters", "planDriveSeconds", "planEstimated", "sourceRouteId",
    ];

    private async Task<SyncEntity> ApplyRouteAsync(Guid userId, MutationDto m, DateTimeOffset now, CancellationToken ct)
    {
        CheckOp(m);
        var row = await FindOwnedAsync(db.Routes, userId, m.EntityId, ct);
        if (m.Op == "delete")
        {
            if (row is null) throw new FieldError("not_found", "Route not found.");
            if (!row.Deleted)
            {
                row.Deleted = true; row.UpdatedAt = now;
                var stops = await db.Stops.Where(s => s.RouteId == row.Id && !s.Deleted).ToListAsync(ct);
                foreach (var s in stops) { s.Deleted = true; s.UpdatedAt = now; }
                var clips = await db.VoiceClips.Where(c => c.RouteId == row.Id && !c.Deleted).ToListAsync(ct);
                foreach (var c in clips) { c.Deleted = true; c.UpdatedAt = now; }
            }
            return row;
        }

        var f = Fields(m);
        RejectUnknown(f, RouteFields);
        if (row is { Deleted: true }) throw new FieldError("deleted", "This route was deleted.");
        if (row is null)
        {
            if (!f.ContainsKey("name") || !f.ContainsKey("routeDate")) throw new FieldError("invalid_field", "name and routeDate are required.");
            row = Create(db.Routes, userId, m.EntityId, now);
        }

        foreach (var (k, v) in f)
        {
            switch (k)
            {
                case "name": row.Name = F.Str(v, k, 80, required: true); break;
                case "routeDate": row.RouteDate = F.Date(v, k); break;
                case "status": row.Status = F.OneOf(v, k, RouteStatuses.All); break;
                case "notes": row.Notes = F.Str(v, k, 2000); break;
                case "startMode": row.StartMode = F.OneOf(v, k, ["gps", "address"]); break;
                case "startLat": row.StartLat = F.Coord(v, k, 90); break;
                case "startLng": row.StartLng = F.Coord(v, k, 180); break;
                case "startAddress": row.StartAddress = F.NullableStr(v, k, 300); break;
                case "endMode": row.EndMode = F.OneOf(v, k, ["open", "start", "address"]); break;
                case "endLat": row.EndLat = F.Coord(v, k, 90); break;
                case "endLng": row.EndLng = F.Coord(v, k, 180); break;
                case "endAddress": row.EndAddress = F.NullableStr(v, k, 300); break;
                case "startTime": row.StartTime = F.Time(v, k); break;
                case "breaks": row.Breaks = F.Breaks(v, k); break;
                case "zones": row.Zones = F.Zones(v, k); break;
                case "orderMode": row.OrderMode = F.OneOf(v, k, ["manual", "optimized"]); break;
                case "optimizedAt": row.OptimizedAt = F.Timestamp(v, k); break;
                case "defaultDwellSeconds": row.DefaultDwellSeconds = F.Int(v, k, 0, 4 * 3600); break;
                case "planMeters": row.PlanMeters = F.NullableInt(v, k, 0, 50_000_000); break;
                case "planDriveSeconds": row.PlanDriveSeconds = F.NullableInt(v, k, 0, 30 * 86_400); break;
                case "planEstimated": row.PlanEstimated = F.Bool(v, k); break;
                case "sourceRouteId": row.SourceRouteId = F.NullableId(v, k); break;
            }
        }
        row.UpdatedAt = now;
        return row;
    }

    // ---------------- import templates ----------------

    public static readonly string[] ImportableStopFields =
        ["line1", "line2", "locality", "city", "region", "postcode", "fullAddress", "recipientName", "phone", "notes", "referenceNumber", "packageCount", "timeWindow", "lat", "lng"];

    private async Task<SyncEntity> ApplyImportTemplateAsync(Guid userId, MutationDto m, DateTimeOffset now, CancellationToken ct)
    {
        CheckOp(m);
        var row = await FindOwnedAsync(db.ImportTemplates, userId, m.EntityId, ct);
        if (m.Op == "delete")
        {
            if (row is null) throw new FieldError("not_found", "Import template not found.");
            if (!row.Deleted) { row.Deleted = true; row.UpdatedAt = now; }
            return row;
        }
        var f = Fields(m);
        RejectUnknown(f, ["name", "signature", "mapping", "headerRow"]);
        if (row is { Deleted: true }) throw new FieldError("deleted", "This import template was deleted.");
        if (row is null)
        {
            if (!f.ContainsKey("signature") || !f.ContainsKey("mapping")) throw new FieldError("invalid_field", "signature and mapping are required.");
            if (await db.ImportTemplates.CountAsync(t => t.UserId == userId && !t.Deleted, ct) >= 100) throw new FieldError("limit", "At most 100 import templates.");
            row = Create(db.ImportTemplates, userId, m.EntityId, now);
        }
        foreach (var (k, v) in f)
        {
            switch (k)
            {
                case "name": row.Name = F.Str(v, k, 80); break;
                case "signature": row.Signature = F.Str(v, k, 2000, required: true); break;
                case "mapping": row.Mapping = F.Mapping(v, k, ImportableStopFields); break;
                case "headerRow": row.HeaderRow = F.Int(v, k, 0, 50); break;
            }
        }
        row.UpdatedAt = now;
        return row;
    }

    // ---------------- stops ----------------

    // ---------------- voice clips ----------------

    /// <summary>
    /// Phones create the clip row (route, length) and may edit the transcript or mark its stops created. Status
    /// and audio are set by the upload endpoint, except that a phone may mark a clip failed (e.g. audio lost).
    /// </summary>
    private async Task<SyncEntity> ApplyVoiceClipAsync(Guid userId, MutationDto m, DateTimeOffset now, CancellationToken ct)
    {
        CheckOp(m);
        var row = await FindOwnedAsync(db.VoiceClips, userId, m.EntityId, ct);
        if (m.Op == "delete")
        {
            if (row is null) throw new FieldError("not_found", "Recording not found.");
            if (!row.Deleted) { row.Deleted = true; row.UpdatedAt = now; }
            return row;
        }
        var f = Fields(m);
        RejectUnknown(f, ["routeId", "durationMs", "status", "transcript", "stopsCreated"]);
        if (row is { Deleted: true }) throw new FieldError("deleted", "This recording was deleted.");
        row ??= await NewVoiceClipAsync(userId, m.EntityId, f.TryGetValue("routeId", out var rid) ? F.Id(rid, "routeId") : null, now, ct);
        foreach (var (k, v) in f)
        {
            switch (k)
            {
                case "routeId":
                    if (F.Id(v, k) != row.RouteId) throw new FieldError("invalid_field", "A recording cannot move to another route.");
                    break;
                case "durationMs": row.DurationMs = F.Int(v, k, 0, VoiceLimits.MaxDurationMs); break;
                case "status":
                    // The server owns the status; a phone's "pending" for a clip already uploaded is stale and ignored.
                    var st = F.OneOf(v, k, VoiceStatuses.All);
                    if (st == VoiceStatuses.Failed && row.Status != VoiceStatuses.Done) row.Status = st;
                    break;
                case "transcript": row.Transcript = F.Str(v, k, VoiceLimits.MaxTranscript); break;
                case "stopsCreated": row.StopsCreated = F.Bool(v, k); break;
            }
        }
        row.UpdatedAt = now;
        return row;
    }

    /// <summary>Creates a clip on a route of the caller's. Also used by the audio upload when it arrives first.</summary>
    public async Task<VoiceClip> NewVoiceClipAsync(Guid userId, Guid id, Guid? routeId, DateTimeOffset now, CancellationToken ct)
    {
        if (routeId is not Guid r) throw new FieldError("invalid_field", "routeId is required.");
        var route = await FindOwnedAsync(db.Routes, userId, r, ct);
        if (route is null || route.Deleted) throw new FieldError("route_missing", "The route of this recording no longer exists.");
        if (await db.VoiceClips.CountAsync(c => c.RouteId == r && !c.Deleted, ct) >= VoiceLimits.MaxClipsPerRoute)
            throw new FieldError("limit", $"A route can have at most {VoiceLimits.MaxClipsPerRoute} recordings.");
        var row = Create(db.VoiceClips, userId, id, now);
        row.RouteId = r;
        return row;
    }

    /// <summary>The caller's clip, or null if it does not exist. Throws if it belongs to someone else.</summary>
    public Task<VoiceClip?> FindVoiceClipAsync(Guid userId, Guid id, CancellationToken ct) => FindOwnedAsync(db.VoiceClips, userId, id, ct);

    private static readonly string[] StopFields =
    [
        "routeId", "stopTypeId", "sequence", "address", "lat", "lng", "locationStatus", "recipientName", "phone", "notes",
        "accessCode", "referenceNumber", "orderPin", "dwellSeconds", "timeWindows", "packageLongitudinal", "packageSide",
        "packageLevel", "packageSize", "packageCount", "status", "legSeconds", "legMeters", "legFrom", "zoneId", "voiceClipId",
        "completedAt", "completedLat", "completedLng", "failureReason", "podNotes", "podSignedBy", "podPhotos", "podSignature",
    ];

    private async Task<SyncEntity> ApplyStopAsync(Guid userId, MutationDto m, DateTimeOffset now, CancellationToken ct)
    {
        CheckOp(m);
        var row = await FindOwnedAsync(db.Stops, userId, m.EntityId, ct);
        if (m.Op == "delete")
        {
            if (row is null) throw new FieldError("not_found", "Stop not found.");
            if (!row.Deleted) { row.Deleted = true; row.UpdatedAt = now; }
            return row;
        }

        var f = Fields(m);
        RejectUnknown(f, StopFields);
        if (row is { Deleted: true }) throw new FieldError("deleted", "This stop was deleted.");

        var isNew = row is null;
        if (isNew && !f.ContainsKey("routeId")) throw new FieldError("invalid_field", "routeId is required.");

        if (f.TryGetValue("routeId", out var rid))
        {
            var routeId = F.Id(rid, "routeId");
            var route = await FindOwnedAsync(db.Routes, userId, routeId, ct);
            if (route is null || route.Deleted) throw new FieldError("route_missing", "The route of this stop no longer exists.");
            if (isNew || row!.RouteId != routeId)
            {
                var count = await db.Stops.CountAsync(s => s.RouteId == routeId && !s.Deleted, ct)
                    + db.Stops.Local.Count(s => s.RouteId == routeId && !s.Deleted && db.Stops.Entry(s).State == EntityState.Added);
                if (count >= MaxStopsPerRoute) throw new FieldError("limit", $"A route can have at most {MaxStopsPerRoute} stops.");
                if (await quota.StopLimitAsync(userId, ct) is int planLimit && count >= planLimit)
                    throw new FieldError("plan_limit", $"The free plan allows {planLimit} stops per route. Upgrade to Lite or Standard for unlimited stops.");
            }
        }

        // Validate everything before touching the row, so a rejected patch leaves nothing half-applied.
        var setters = new List<Action<Stop>>();
        foreach (var (k, v) in f)
        {
            switch (k)
            {
                case "routeId": { var x = F.Id(v, k); setters.Add(s => s.RouteId = x); break; }
                case "stopTypeId":
                {
                    var x = F.NullableId(v, k);
                    if (x is Guid tid)
                    {
                        var t = await FindOwnedAsync(db.StopTypes, userId, tid, ct);
                        if (t is null || t.Deleted) throw new FieldError("stop_type_missing", "That stop type no longer exists.");
                    }
                    setters.Add(s => s.StopTypeId = x); break;
                }
                case "sequence": { var x = F.Int(v, k, 0, 1_000_000); setters.Add(s => s.Sequence = x); break; }
                case "address": { var x = F.Addr(v, k); setters.Add(s => s.Address = x); break; }
                case "lat": { var x = F.Coord(v, k, 90); setters.Add(s => s.Lat = x); break; }
                case "lng": { var x = F.Coord(v, k, 180); setters.Add(s => s.Lng = x); break; }
                case "locationStatus": { var x = F.OneOf(v, k, LocationStatuses.All); setters.Add(s => s.LocationStatus = x); break; }
                case "recipientName": { var x = F.Str(v, k, 120); setters.Add(s => s.RecipientName = x); break; }
                case "phone": { var x = F.Str(v, k, 40); setters.Add(s => s.Phone = x); break; }
                case "notes": { var x = F.Str(v, k, 2000); setters.Add(s => s.Notes = x); break; }
                case "accessCode": { var x = F.Str(v, k, 80); setters.Add(s => s.AccessCode = x); break; }
                case "referenceNumber": { var x = F.Str(v, k, 80); setters.Add(s => s.ReferenceNumber = x); break; }
                case "orderPin": { var x = F.OneOf(v, k, OrderPins.All); setters.Add(s => s.OrderPin = x); break; }
                case "dwellSeconds": { var x = F.NullableInt(v, k, 0, 4 * 3600); setters.Add(s => s.DwellSeconds = x); break; }
                case "timeWindows": { var x = F.Windows(v, k); setters.Add(s => s.TimeWindows = x); break; }
                case "packageLongitudinal": { var x = F.OneOf(v, k, PackageSlots.Longitudinal); setters.Add(s => s.PackageLongitudinal = x); break; }
                case "packageSide": { var x = F.OneOf(v, k, PackageSlots.Side); setters.Add(s => s.PackageSide = x); break; }
                case "packageLevel": { var x = F.OneOf(v, k, PackageSlots.Level); setters.Add(s => s.PackageLevel = x); break; }
                case "packageSize": { var x = F.OneOf(v, k, PackageSlots.Size); setters.Add(s => s.PackageSize = x); break; }
                case "packageCount": { var x = F.Int(v, k, 1, 999); setters.Add(s => s.PackageCount = x); break; }
                case "status": { var x = F.OneOf(v, k, StopStatuses.All); setters.Add(s => s.Status = x); break; }
                case "legSeconds": { var x = F.NullableInt(v, k, 0, 3 * 86_400); setters.Add(s => s.LegSeconds = x); break; }
                case "legMeters": { var x = F.NullableInt(v, k, 0, 10_000_000); setters.Add(s => s.LegMeters = x); break; }
                case "legFrom": { var x = F.NullableStr(v, k, 40); setters.Add(s => s.LegFrom = x); break; }
                case "zoneId": { var x = F.NullableId(v, k); setters.Add(s => s.ZoneId = x); break; }
                case "voiceClipId": { var x = F.NullableId(v, k); setters.Add(s => s.VoiceClipId = x); break; }
                case "completedAt": { var x = F.Timestamp(v, k); setters.Add(s => s.CompletedAt = x); break; }
                case "completedLat": { var x = F.Coord(v, k, 90); setters.Add(s => s.CompletedLat = x); break; }
                case "completedLng": { var x = F.Coord(v, k, 180); setters.Add(s => s.CompletedLng = x); break; }
                case "failureReason": { var x = F.OneOf(v, k, FailureReasons.All); setters.Add(s => s.FailureReason = x); break; }
                case "podNotes": { var x = F.Str(v, k, 2000); setters.Add(s => s.PodNotes = x); break; }
                case "podSignedBy": { var x = F.Str(v, k, 80); setters.Add(s => s.PodSignedBy = x); break; }
                case "podPhotos": { var x = F.IdList(v, k, 5); setters.Add(s => s.PodPhotos = x); break; }
                case "podSignature": { var x = F.NullableId(v, k); setters.Add(s => s.PodSignature = x); break; }
            }
        }

        row ??= Create(db.Stops, userId, m.EntityId, now);
        foreach (var set in setters) set(row);
        if ((row.Lat is null) != (row.Lng is null)) throw new FieldError("invalid_field", "lat and lng must be set together.");
        if (row.Lat is null) row.LocationStatus = LocationStatuses.Missing;
        else if (row.LocationStatus == LocationStatuses.Missing) row.LocationStatus = LocationStatuses.Exact;
        row.UpdatedAt = now;
        return row;
    }
}
