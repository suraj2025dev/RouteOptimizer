namespace RouteOptimizer.Tests;

using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Optimization;
using RouteOptimizer.Infrastructure.Routing;

public class RouteSolverTests
{
    private sealed class StraightLine : ITravelMatrixProvider
    {
        public Task<TravelMatrix> GetAsync(IReadOnlyList<PointDto> points, string cc, CancellationToken ct) =>
            Task.FromResult(StraightLineMatrix.Build(points, cc));
    }

    private static readonly OrToolsRouteSolver Solver = new(new StraightLine());
    private static readonly PointDto Depot = new(27.70, 85.30);

    // Stops on a line going east from the depot: the obvious order is by longitude.
    private static OptStopDto S(int i, string? pin = null, params string[] windows) =>
        new(Guid.Parse($"00000000-0000-0000-0000-{i:D12}"), 27.70, 85.30 + i * 0.01, 120, windows.ToList(), pin);

    private static OptimizeRequest Req(List<OptStopDto> stops, string end = "open", List<BreakDto>? breaks = null, List<ZoneDto>? zones = null, int start = 8 * 3600) =>
        new("NP", Depot, end, null, start, 120, stops, breaks, zones);

    private static List<int> Order(OptimizeResponse r) => r.Stops.Select(s => (int)(s.Id.ToByteArray()[15] | s.Id.ToByteArray()[14] << 8)).ToList();
    private static int Num(Guid g) => int.Parse(g.ToString()[^12..]);
    private static List<int> Nums(OptimizeResponse r) => r.Stops.Select(s => Num(s.Id)).ToList();

    [Fact]
    public async Task Shuffled_line_comes_back_in_order()
    {
        var stops = new[] { 5, 2, 8, 1, 4, 7, 3, 6 }.Select(i => S(i)).ToList();
        var r = await Solver.SolveAsync(Req(stops), default);
        Assert.Equal([1, 2, 3, 4, 5, 6, 7, 8], Nums(r));
        Assert.True(r.Estimated);
        Assert.Equal(0, r.Stops[0].Sequence);
        Assert.Null(r.Stops[0].PreviousStopId);
        Assert.Equal(r.Stops[0].Id, r.Stops[1].PreviousStopId);
        Assert.True(r.Stops.Zip(r.Stops.Skip(1)).All(p => p.Second.ArrivalSeconds >= p.First.DepartureSeconds + p.Second.LegSeconds));
    }

    [Fact]
    public async Task First_and_last_pins_are_respected()
    {
        var stops = Enumerable.Range(1, 8).Select(i => S(i, i == 2 ? "last" : i == 7 ? "first" : null)).ToList();
        var r = await Solver.SolveAsync(Req(stops), default);
        Assert.Equal(7, Nums(r)[0]);
        Assert.Equal(2, Nums(r)[^1]);
    }

    [Fact]
    public async Task Asap_comes_right_after_first()
    {
        var stops = Enumerable.Range(1, 6).Select(i => S(i, i == 6 ? "asap" : i == 4 ? "first" : null)).ToList();
        var r = await Solver.SolveAsync(Req(stops), default);
        Assert.Equal([4, 6], Nums(r).Take(2));
    }

    [Fact]
    public async Task Time_window_reorders_and_waits()
    {
        // Stop 1 (closest) can only be visited from 10:00, so it goes last and the driver waits for it.
        var stops = new List<OptStopDto> { S(1, null, "10:00-11:00"), S(2), S(3) };
        var r = await Solver.SolveAsync(Req(stops), default);
        Assert.Equal(1, Nums(r)[^1]);
        var s1 = r.Stops.Single(s => Num(s.Id) == 1);
        Assert.True(s1.ArrivalSeconds >= 10 * 3600);
        Assert.False(s1.Late);
    }

    [Fact]
    public async Task Impossible_window_is_planned_late_with_a_warning()
    {
        var stops = new List<OptStopDto> { S(1, null, "06:00-07:00"), S(2) };
        var r = await Solver.SolveAsync(Req(stops), default);
        Assert.True(r.Stops.Single(s => Num(s.Id) == 1).Late);
        Assert.Contains(r.Warnings, w => w.Contains("arrival window"));
    }

    [Fact]
    public async Task Zones_are_driven_in_order()
    {
        // Zone A holds stops 5-8 (east), zone B holds 1-4 (west); A must come first despite being further.
        List<double[]> Box(double lngFrom, double lngTo) => [[27.69, lngFrom], [27.69, lngTo], [27.71, lngTo], [27.71, lngFrom]];
        var a = new ZoneDto(Guid.NewGuid(), "A", 0, Box(85.345, 85.385));
        var b = new ZoneDto(Guid.NewGuid(), "B", 1, Box(85.305, 85.345));
        var stops = Enumerable.Range(1, 8).Select(i => S(i)).ToList();
        var r = await Solver.SolveAsync(Req(stops, zones: [a, b]), default);
        Assert.All(r.Stops.Take(4), s => Assert.Equal(a.Id, s.ZoneId));
        Assert.All(r.Stops.Skip(4), s => Assert.Equal(b.Id, s.ZoneId));
    }

    [Fact]
    public async Task Break_is_taken_within_its_window()
    {
        var stops = Enumerable.Range(1, 10).Select(i => S(i) with { DwellSeconds = 900 }).ToList();
        var brk = new BreakDto(Guid.NewGuid(), 30, "09:00", "09:30");
        var r = await Solver.SolveAsync(Req(stops, breaks: [brk]), default);
        var pb = Assert.Single(r.Breaks);
        Assert.InRange(pb.StartSeconds, 9 * 3600, 9 * 3600 + 1800);
        // No stop is visited during the break.
        Assert.DoesNotContain(r.Stops, s => s.ArrivalSeconds < pb.StartSeconds + 1800 && s.DepartureSeconds > pb.StartSeconds);
    }

    [Fact]
    public async Task Return_to_start_counts_the_way_back()
    {
        var stops = Enumerable.Range(1, 3).Select(i => S(i)).ToList();
        var open = await Solver.SolveAsync(Req(stops, "open"), default);
        var back = await Solver.SolveAsync(Req(stops, "start"), default);
        Assert.Equal(0, open.EndLegSeconds);
        Assert.True(back.EndLegSeconds > 0);
        Assert.True(back.TotalMeters > open.TotalMeters);
    }

    [Fact]
    public async Task Rejects_bad_input()
    {
        await Assert.ThrowsAsync<AppError>(() => Solver.SolveAsync(Req([]), default));
        await Assert.ThrowsAsync<AppError>(() => Solver.SolveAsync(Req([S(1, null, "11:00-09:00")]), default));
        await Assert.ThrowsAsync<AppError>(() => Solver.SolveAsync(Req([S(1), S(1)]), default));
    }

    [Fact]
    public async Task Five_hundred_random_stops_solve_in_time()
    {
        var rnd = new Random(7);
        var stops = Enumerable.Range(1, 500).Select(i => new OptStopDto(Guid.NewGuid(), 27.65 + rnd.NextDouble() * 0.1, 85.25 + rnd.NextDouble() * 0.12, 90, [], null)).ToList();
        var sw = System.Diagnostics.Stopwatch.StartNew();
        var r = await Solver.SolveAsync(Req(stops), default);
        Assert.Equal(500, r.Stops.Count);
        Assert.Equal(500, r.Stops.Select(s => s.Id).Distinct().Count());
        Assert.True(sw.Elapsed < TimeSpan.FromSeconds(40), $"took {sw.Elapsed}");
    }

    [Fact]
    public void Point_in_polygon()
    {
        List<double[]> sq = [[0, 0], [0, 1], [1, 1], [1, 0]];
        Assert.True(Geo.InPolygon(0.5, 0.5, sq));
        Assert.False(Geo.InPolygon(1.5, 0.5, sq));
    }
}
