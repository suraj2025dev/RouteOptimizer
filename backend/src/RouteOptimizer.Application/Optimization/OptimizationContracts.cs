namespace RouteOptimizer.Application.Optimization;

/// <summary>
/// A request to order a route. The phone sends the stops it has (so optimising works on stops not yet uploaded),
/// and gets back an order and timings that it saves like any other edit. All times are seconds since local midnight
/// of the route's day.
/// </summary>
public sealed record OptimizeRequest(
    string CountryCode,
    PointDto Start,
    /// <summary>open (finish at the last stop), start (return to the start) or address (finish at <see cref="End"/>).</summary>
    string EndMode,
    PointDto? End,
    int StartSeconds,
    int DefaultDwellSeconds,
    List<OptStopDto> Stops,
    List<BreakDto>? Breaks,
    List<ZoneDto>? Zones);

public sealed record PointDto(double Lat, double Lng);

public sealed record OptStopDto(
    Guid Id, double Lat, double Lng, int? DwellSeconds,
    /// <summary>"HH:mm-HH:mm" windows.</summary>
    List<string>? TimeWindows,
    /// <summary>none, first, asap or last.</summary>
    string? OrderPin);

public sealed record BreakDto(Guid Id, int DurationMinutes, string WindowStart, string WindowEnd);

/// <summary>A lasso zone. Zones are driven in <see cref="Order"/>; a stop belongs to the first zone whose loop contains it.</summary>
public sealed record ZoneDto(Guid Id, string Name, int Order, List<double[]> Polygon);

public sealed record PlannedStopDto(
    Guid Id, int Sequence, int ArrivalSeconds, int DepartureSeconds, int LegSeconds, int LegMeters,
    Guid? PreviousStopId, Guid? ZoneId, bool Late, int WaitSeconds);

public sealed record PlannedBreakDto(Guid Id, int StartSeconds, Guid? AfterStopId);

public sealed record OptimizeResponse(
    List<PlannedStopDto> Stops,
    List<PlannedBreakDto> Breaks,
    int EndArrivalSeconds,
    int EndLegSeconds,
    int EndLegMeters,
    int TotalMeters,
    int TotalDriveSeconds,
    /// <summary>true when road times were not available and straight-line estimates were used.</summary>
    bool Estimated,
    /// <summary>Notes for the driver, e.g. "2 stops cannot be reached in their window".</summary>
    List<string> Warnings);

/// <summary>Travel times and distances between points.</summary>
public sealed record TravelMatrix(int[,] Seconds, int[,] Meters, bool Estimated);

public interface ITravelMatrixProvider
{
    Task<TravelMatrix> GetAsync(IReadOnlyList<PointDto> points, string countryCode, CancellationToken ct);
}

public interface IRouteSolver
{
    Task<OptimizeResponse> SolveAsync(OptimizeRequest request, CancellationToken ct);
}
