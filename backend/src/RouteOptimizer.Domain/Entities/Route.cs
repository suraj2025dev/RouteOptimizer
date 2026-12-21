namespace RouteOptimizer.Domain.Entities;

public class Route : SyncEntity
{
    public string Name { get; set; } = "";
    /// <summary>The day the route is driven, in the driver's local calendar.</summary>
    public DateOnly RouteDate { get; set; }
    /// <summary>planning, active or done.</summary>
    public string Status { get; set; } = RouteStatuses.Planning;
    public string Notes { get; set; } = "";
    /// <summary>The route's start/end are configured in milestone 2 (optimiser); the columns exist from the start.</summary>
    public string StartMode { get; set; } = "gps";
    public double? StartLat { get; set; }
    public double? StartLng { get; set; }
    public string? StartAddress { get; set; }
    public string EndMode { get; set; } = "open";
    public double? EndLat { get; set; }
    public double? EndLng { get; set; }
    public string? EndAddress { get; set; }
    /// <summary>"HH:mm" planned start time, or null for "now".</summary>
    public string? StartTime { get; set; }
}

public static class RouteStatuses
{
    public const string Planning = "planning";
    public const string Active = "active";
    public const string Done = "done";
    public static readonly string[] All = [Planning, Active, Done];
}
