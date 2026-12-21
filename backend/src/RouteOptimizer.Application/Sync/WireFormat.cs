namespace RouteOptimizer.Application.Sync;

using System.Text.Json;
using RouteOptimizer.Domain.Entities;

/// <summary>How synced rows look on the wire (camelCase, the same names the app's local database uses).</summary>
public static class WireFormat
{
    private static Dictionary<string, object?> Base(SyncEntity e) => new()
    {
        ["id"] = e.Id, ["version"] = e.Version, ["deleted"] = e.Deleted,
        ["createdAt"] = e.CreatedAt, ["updatedAt"] = e.UpdatedAt,
    };

    public static Dictionary<string, object?> ToWire(StopType t)
    {
        var d = Base(t);
        if (t.Deleted) return d;
        d["name"] = t.Name; d["kind"] = t.Kind; d["builtIn"] = t.BuiltIn; d["color"] = t.Color;
        d["defaultOrderPin"] = t.DefaultOrderPin; d["defaultDwellSeconds"] = t.DefaultDwellSeconds;
        d["defaultWindowStart"] = t.DefaultWindowStart; d["defaultWindowEnd"] = t.DefaultWindowEnd; d["sortOrder"] = t.SortOrder;
        return d;
    }

    public static Dictionary<string, object?> ToWire(Route r)
    {
        var d = Base(r);
        if (r.Deleted) return d;
        d["name"] = r.Name; d["routeDate"] = r.RouteDate.ToString("yyyy-MM-dd"); d["status"] = r.Status; d["notes"] = r.Notes;
        d["startMode"] = r.StartMode; d["startLat"] = r.StartLat; d["startLng"] = r.StartLng; d["startAddress"] = r.StartAddress;
        d["endMode"] = r.EndMode; d["endLat"] = r.EndLat; d["endLng"] = r.EndLng; d["endAddress"] = r.EndAddress;
        d["startTime"] = r.StartTime;
        d["breaks"] = JsonDocument.Parse(r.Breaks).RootElement.Clone();
        d["zones"] = JsonDocument.Parse(r.Zones).RootElement.Clone();
        d["orderMode"] = r.OrderMode; d["optimizedAt"] = r.OptimizedAt; d["defaultDwellSeconds"] = r.DefaultDwellSeconds;
        d["planMeters"] = r.PlanMeters; d["planDriveSeconds"] = r.PlanDriveSeconds; d["planEstimated"] = r.PlanEstimated;
        d["sourceRouteId"] = r.SourceRouteId;
        return d;
    }

    public static Dictionary<string, object?> ToWire(ImportTemplate t)
    {
        var d = Base(t);
        if (t.Deleted) return d;
        d["name"] = t.Name; d["signature"] = t.Signature; d["mapping"] = JsonDocument.Parse(t.Mapping).RootElement.Clone(); d["headerRow"] = t.HeaderRow;
        return d;
    }

    public static Dictionary<string, object?> ToWire(VoiceClip c)
    {
        var d = Base(c);
        d["routeId"] = c.RouteId;
        if (c.Deleted) return d;
        d["durationMs"] = c.DurationMs; d["status"] = c.Status; d["transcript"] = c.Transcript;
        d["stopsCreated"] = c.StopsCreated; d["hasAudio"] = c.AudioPath is not null;
        return d;
    }

    public static Dictionary<string, object?> ToWire(Stop s)
    {
        var d = Base(s);
        d["routeId"] = s.RouteId;
        if (s.Deleted) return d;
        d["stopTypeId"] = s.StopTypeId; d["sequence"] = s.Sequence;
        d["address"] = new Dictionary<string, string>
        {
            ["line1"] = s.Address.Line1, ["line2"] = s.Address.Line2, ["locality"] = s.Address.Locality, ["city"] = s.Address.City,
            ["region"] = s.Address.Region, ["postcode"] = s.Address.Postcode, ["countryCode"] = s.Address.CountryCode,
        };
        d["lat"] = s.Lat; d["lng"] = s.Lng; d["locationStatus"] = s.LocationStatus;
        d["recipientName"] = s.RecipientName; d["phone"] = s.Phone; d["notes"] = s.Notes; d["accessCode"] = s.AccessCode;
        d["referenceNumber"] = s.ReferenceNumber; d["orderPin"] = s.OrderPin; d["dwellSeconds"] = s.DwellSeconds;
        d["timeWindows"] = s.TimeWindows; d["packageLongitudinal"] = s.PackageLongitudinal; d["packageSide"] = s.PackageSide;
        d["packageLevel"] = s.PackageLevel; d["packageSize"] = s.PackageSize; d["packageCount"] = s.PackageCount; d["status"] = s.Status;
        d["legSeconds"] = s.LegSeconds; d["legMeters"] = s.LegMeters; d["legFrom"] = s.LegFrom; d["zoneId"] = s.ZoneId; d["voiceClipId"] = s.VoiceClipId;
        d["completedAt"] = s.CompletedAt; d["completedLat"] = s.CompletedLat; d["completedLng"] = s.CompletedLng;
        d["failureReason"] = s.FailureReason; d["podNotes"] = s.PodNotes; d["podSignedBy"] = s.PodSignedBy;
        d["podPhotos"] = s.PodPhotos; d["podSignature"] = s.PodSignature;
        return d;
    }
}
