namespace RouteOptimizer.Domain.Entities;

/// <summary>
/// Delivery and Pickup are built in; drivers can add their own colour-coded types (for example "Business hours")
/// whose presets fill in order pin, dwell time and an arrival window on new stops.
/// </summary>
public class StopType : SyncEntity
{
    public string Name { get; set; } = "";
    /// <summary>delivery, pickup or custom.</summary>
    public string Kind { get; set; } = StopKinds.Custom;
    public bool BuiltIn { get; set; }
    /// <summary>#RRGGBB</summary>
    public string Color { get; set; } = "#2E7D32";
    public string DefaultOrderPin { get; set; } = OrderPins.None;
    public int? DefaultDwellSeconds { get; set; }
    /// <summary>"HH:mm" local time, or null.</summary>
    public string? DefaultWindowStart { get; set; }
    public string? DefaultWindowEnd { get; set; }
    public int SortOrder { get; set; }
}

public static class StopKinds
{
    public const string Delivery = "delivery";
    public const string Pickup = "pickup";
    public const string Custom = "custom";
    public static readonly string[] All = [Delivery, Pickup, Custom];
}

public static class OrderPins
{
    public const string None = "none";
    public const string First = "first";
    public const string Last = "last";
    public const string Asap = "asap";
    public static readonly string[] All = [None, First, Last, Asap];
}
