namespace RouteOptimizer.Domain.Entities;

using RouteOptimizer.Domain.Addresses;

public class Stop : SyncEntity
{
    public Guid RouteId { get; set; }
    public Guid? StopTypeId { get; set; }
    /// <summary>Position in the route (0-based). Gaps are allowed; the order is by Sequence then CreatedAt.</summary>
    public int Sequence { get; set; }

    public Address Address { get; set; } = new();
    public double? Lat { get; set; }
    public double? Lng { get; set; }
    /// <summary>exact (house-level match or pin), approximate (street/area match: driver must confirm), missing (no position).</summary>
    public string LocationStatus { get; set; } = LocationStatuses.Missing;

    public string RecipientName { get; set; } = "";
    public string Phone { get; set; } = "";
    public string Notes { get; set; } = "";
    public string AccessCode { get; set; } = "";
    public string ReferenceNumber { get; set; } = "";

    public string OrderPin { get; set; } = OrderPins.None;
    public int? DwellSeconds { get; set; }
    /// <summary>Arrival windows as "HH:mm-HH:mm" strings; empty means any time.</summary>
    public List<string> TimeWindows { get; set; } = [];

    // Package Finder: where the parcel sits in the vehicle.
    public string PackageLongitudinal { get; set; } = "";  // front | middle | rear
    public string PackageSide { get; set; } = "";          // left | right
    public string PackageLevel { get; set; } = "";         // floor | shelf
    public string PackageSize { get; set; } = "";          // small | medium | large | box | envelope | bag
    public int PackageCount { get; set; } = 1;

    /// <summary>pending, delivered or failed (delivery flow arrives in milestone 3).</summary>
    public string Status { get; set; } = StopStatuses.Pending;

    /// <summary>Road time and distance to this stop from <see cref="LegFrom"/> ("start" or the previous stop's id),
    /// saved by the optimiser so the phone can show ETAs offline. If the stop before it changes, the app estimates.</summary>
    public int? LegSeconds { get; set; }
    public int? LegMeters { get; set; }
    public string? LegFrom { get; set; }
    public Guid? ZoneId { get; set; }
    /// <summary>The dictation this stop came from, so the driver can replay it.</summary>
    public Guid? VoiceClipId { get; set; }

    // Proof of delivery: when and where the stop was completed, why it failed, photos and signature (file ids).
    public DateTimeOffset? CompletedAt { get; set; }
    public double? CompletedLat { get; set; }
    public double? CompletedLng { get; set; }
    public string FailureReason { get; set; } = "";
    public string PodNotes { get; set; } = "";
    public string PodSignedBy { get; set; } = "";
    public List<Guid> PodPhotos { get; set; } = [];
    public Guid? PodSignature { get; set; }
}

public static class LocationStatuses
{
    public const string Exact = "exact";
    public const string Approximate = "approximate";
    public const string Missing = "missing";
    public static readonly string[] All = [Exact, Approximate, Missing];
}

public static class StopStatuses
{
    public const string Pending = "pending";
    public const string Delivered = "delivered";
    public const string Failed = "failed";
    public static readonly string[] All = [Pending, Delivered, Failed];
}

public static class FailureReasons
{
    public static readonly string[] All = ["", "not_home", "wrong_address", "business_closed", "refused", "no_access", "damaged", "other"];
}

public static class PackageSlots
{
    public static readonly string[] Longitudinal = ["", "front", "middle", "rear"];
    public static readonly string[] Side = ["", "left", "right"];
    public static readonly string[] Level = ["", "floor", "shelf"];
    public static readonly string[] Size = ["", "envelope", "small", "medium", "large", "box", "bag"];
}
