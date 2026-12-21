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

    /// <summary>JSON list of breaks: [{ id, durationMinutes, windowStart, windowEnd, plannedStart?, afterStopId? }].</summary>
    public string Breaks { get; set; } = "[]";
    /// <summary>JSON list of lasso zones: [{ id, name, color, order, polygon: [[lat, lng], ...] }].</summary>
    public string Zones { get; set; } = "[]";
    /// <summary>optimized after an optimisation; manual once the driver drags a stop.</summary>
    public string OrderMode { get; set; } = "manual";
    public DateTimeOffset? OptimizedAt { get; set; }
    public int DefaultDwellSeconds { get; set; } = 120;
    public int? PlanMeters { get; set; }
    public int? PlanDriveSeconds { get; set; }
    public bool PlanEstimated { get; set; }
    /// <summary>The route this one was copied or carried over from.</summary>
    public Guid? SourceRouteId { get; set; }
}

public static class RouteStatuses
{
    public const string Planning = "planning";
    public const string Active = "active";
    public const string Done = "done";
    public static readonly string[] All = [Planning, Active, Done];
}
