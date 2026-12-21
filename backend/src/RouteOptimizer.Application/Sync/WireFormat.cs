namespace RouteOptimizer.Application.Sync;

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
        return d;
    }
}
