namespace RouteOptimizer.Infrastructure.Routing;

using Google.OrTools.ConstraintSolver;
using Google.Protobuf.WellKnownTypes;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Optimization;

/// <summary>
/// Orders a route with Google OR-Tools (free, open source): fastest order by road time, honouring
/// arrival windows (waiting allowed; arriving late is allowed but costly), First / ASAP / Last pins, lasso zones driven
/// in their order, and rest breaks within their windows.
/// </summary>
public sealed class OrToolsRouteSolver(ITravelMatrixProvider matrices) : IRouteSolver
{
    public const int MaxStops = 500;
    public const int MaxBreaks = 8;
    private const long LatePenaltyPerSecond = 50;
    private static readonly SemaphoreSlim Gate = new(Math.Max(1, Environment.ProcessorCount - 1));

    public async Task<OptimizeResponse> SolveAsync(OptimizeRequest req, CancellationToken ct)
    {
        Validate(req);
        var stops = req.Stops;
        var endMode = req.EndMode;
        var hasEndNode = endMode == "address";
        var points = new List<PointDto> { req.Start };
        points.AddRange(stops.Select(s => new PointDto(s.Lat, s.Lng)));
        if (hasEndNode) points.Add(req.End!);

        var matrix = await matrices.GetAsync(points, req.CountryCode, ct);
        await Gate.WaitAsync(ct);
        try
        {
            return await Task.Run(() => Solve(req, matrix), ct);
        }
        finally
        {
            Gate.Release();
        }
    }

    private static void Validate(OptimizeRequest r)
    {
        if (r.Stops is null || r.Stops.Count == 0) throw AppError.Validation("There are no stops with a location to plan.");
        if (r.Stops.Count > MaxStops) throw AppError.Validation($"At most {MaxStops} stops can be planned at once.");
        if (r.Stops.Select(s => s.Id).Distinct().Count() != r.Stops.Count) throw AppError.Validation("A stop appears twice.");
        if (r.EndMode is not ("open" or "start" or "address")) throw AppError.Validation("End must be open, start or address.");
        if (r.EndMode == "address" && r.End is null) throw AppError.Validation("The end address has no position.");
        if (r.StartSeconds is < 0 or > 86_400) throw AppError.Validation("Start time is out of range.");
        if ((r.Breaks?.Count ?? 0) > MaxBreaks) throw AppError.Validation($"At most {MaxBreaks} breaks.");
        if (r.DefaultDwellSeconds is < 0 or > 4 * 3600) throw AppError.Validation("Default time at stop is out of range.");
        foreach (var p in r.Stops.Select(s => new PointDto(s.Lat, s.Lng)).Append(r.Start).Concat(r.End is null ? [] : [r.End]))
            if (double.IsNaN(p.Lat) || Math.Abs(p.Lat) > 90 || Math.Abs(p.Lng) > 180) throw AppError.Validation("A position is out of range.");
        foreach (var s in r.Stops) _ = Windows(s);
    }

    /// <summary>Parsed, sorted windows in seconds since midnight.</summary>
    internal static List<(int Start, int End)> Windows(OptStopDto s)
    {
        var list = new List<(int, int)>();
        foreach (var w in s.TimeWindows ?? [])
        {
            var p = w.Split('-');
            if (p.Length != 2) throw AppError.Validation($"Bad window '{w}'.");
            int a, b;
            try { a = Geo.ParseHm(p[0]); b = p[1] == "24:00" ? 86_400 : Geo.ParseHm(p[1]); }
            catch (FormatException) { throw AppError.Validation($"Bad window '{w}'."); }
            if (b <= a) throw AppError.Validation($"Bad window '{w}'.");
            list.Add((a, b));
        }
        list.Sort();
        return list;
    }

    private static OptimizeResponse Solve(OptimizeRequest req, TravelMatrix m)
    {
        var stops = req.Stops;
        var n = stops.Count;
        var hasEndNode = req.EndMode == "address";
        var nodeCount = n + 1 + (hasEndNode ? 1 : 0);
        var endNode = hasEndNode ? n + 1 : 0;
        var dwell = new long[nodeCount];
        for (var i = 0; i < n; i++) dwell[i + 1] = stops[i].DwellSeconds ?? req.DefaultDwellSeconds;

        // Open end: the route finishes at the last stop, so coming "back" costs nothing.
        long Travel(int from, int to) => to == 0 && req.EndMode == "open" ? 0 : m.Seconds[from, to];

        var manager = new RoutingIndexManager(nodeCount, 1, [0], [endNode]);
        var routing = new RoutingModel(manager);

        LongLongToLong timeCb = (fi, ti) =>
        {
            var f = manager.IndexToNode(fi);
            var t = manager.IndexToNode(ti);
            return Travel(f, t) + dwell[f];
        };
        LongLongToLong costCb = (fi, ti) => Travel(manager.IndexToNode(fi), manager.IndexToNode(ti));
        var timeIdx = routing.RegisterTransitCallback(timeCb);
        var costIdx = routing.RegisterTransitCallback(costCb);
        routing.SetArcCostEvaluatorOfAllVehicles(costIdx);

        const long horizon = 3 * 86_400;
        routing.AddDimension(timeIdx, 86_400, horizon, false, "time");
        var time = routing.GetMutableDimension("time");
        time.CumulVar(routing.Start(0)).SetRange(req.StartSeconds, req.StartSeconds);
        // Finish as early as possible: waiting at a closed stop costs the same as driving.
        time.SetSpanCostCoefficientForVehicle(1, 0);

        // Windows: waiting for the start is allowed; arriving after the end is allowed but penalised, so a
        // tight day still gets a plan and the app shows which stops will be late.
        var windows = stops.Select(Windows).ToList();
        for (var i = 0; i < n; i++)
        {
            var w = windows[i];
            if (w.Count == 0) continue;
            var cumul = time.CumulVar(manager.NodeToIndex(i + 1));
            cumul.SetMin(w[0].Start);
            for (var k = 1; k < w.Count; k++)
                if (w[k].Start > w[k - 1].End) cumul.RemoveInterval(w[k - 1].End + 1, w[k].Start - 1);
            time.SetCumulVarSoftUpperBound(manager.NodeToIndex(i + 1), w[^1].End, LatePenaltyPerSecond);
        }

        // Pins and zones: each stop gets a range of positions in the route.
        var zoneOf = AssignZones(req);
        var ranks = RankRanges(stops, zoneOf, req.Zones ?? []);
        LongToLong one = idx => manager.IndexToNode(idx) is var node && node >= 1 && node <= n ? 1 : 0;
        var rankIdx = routing.RegisterUnaryTransitCallback(one);
        routing.AddDimension(rankIdx, 0, n + 2, true, "rank");
        var rank = routing.GetMutableDimension("rank");
        var constrained = false;
        for (var i = 0; i < n; i++)
        {
            var (lo, hi) = ranks[i];
            if (lo == 1 && hi == n) continue;
            constrained = true;
            // The rank cumul at a stop counts the stops before it (the start contributes 0).
            rank.CumulVar(manager.NodeToIndex(i + 1)).SetRange(lo - 1, hi - 1);
        }

        // Breaks.
        var breakVars = new List<(BreakDto Dto, IntervalVar Var)>();
        var warnings = new List<string>();
        var solver = routing.solver();
        foreach (var b in req.Breaks ?? [])
        {
            int ws, we;
            try { ws = Geo.ParseHm(b.WindowStart); we = Geo.ParseHm(b.WindowEnd); }
            catch (FormatException) { throw AppError.Validation("A break has a bad window."); }
            if (b.DurationMinutes is < 1 or > 240) throw AppError.Validation("A break must be 1 to 240 minutes.");
            if (we < ws) throw AppError.Validation("A break window must end after it starts.");
            if (we < req.StartSeconds)
            {
                warnings.Add($"A break ({b.WindowStart}–{b.WindowEnd}) is before the route starts and was left out.");
                continue;
            }
            var iv = solver.MakeFixedDurationIntervalVar(Math.Max(ws, req.StartSeconds), we, b.DurationMinutes * 60, false, $"break-{b.Id}");
            breakVars.Add((b, iv));
        }
        if (breakVars.Count > 0)
        {
            var ivs = new IntervalVarVector();
            foreach (var (_, iv) in breakVars) { ivs.Add(iv); routing.AddIntervalToAssignment(iv); }
            var visit = new long[nodeCount];
            for (var node = 0; node < nodeCount; node++) visit[node] = dwell[node];
            time.SetBreakIntervalsOfVehicle(ivs, 0, visit);
        }

        var p = operations_research_constraint_solver.DefaultRoutingSearchParameters();
        p.FirstSolutionStrategy = constrained ? FirstSolutionStrategy.Types.Value.ParallelCheapestInsertion : FirstSolutionStrategy.Types.Value.PathCheapestArc;
        p.LocalSearchMetaheuristic = LocalSearchMetaheuristic.Types.Value.GuidedLocalSearch;
        p.TimeLimit = new Duration { Seconds = Math.Clamp(1 + n / 40, 1, 20) };

        var solution = routing.SolveWithParameters(p);
        if (solution is null)
        {
            if (breakVars.Count > 0)
            {
                // Breaks that cannot fit make the problem impossible; plan without them and say so.
                var retry = req with { Breaks = [] };
                var r = Solve(retry, m);
                r.Warnings.Insert(0, "The breaks could not fit in their windows, so the route was planned without them.");
                return r;
            }
            throw new AppError("no_solution", "No order fits these pins and zones. Remove a First/Last pin or a zone and try again.", 422);
        }

        // Read the plan.
        var planned = new List<PlannedStopDto>();
        var idx = routing.Start(0);
        int prevNode = 0;
        long prevDeparture = req.StartSeconds;
        Guid? prevId = null;
        var breaks = breakVars.Select(b => (b.Dto, Start: solution.StartValue(b.Var))).OrderBy(b => b.Start).ToList();
        int totalMeters = 0, totalDrive = 0, seq = 0;
        while (!routing.IsEnd(idx = solution.Value(routing.NextVar(idx))))
        {
            var node = manager.IndexToNode(idx);
            var s = stops[node - 1];
            var leg = (int)Travel(prevNode, node);
            var legM = m.Meters[prevNode, node];
            var arrival = solution.Min(time.CumulVar(idx));
            var breakTime = breaks.Where(b => b.Start >= prevDeparture && b.Start < arrival).Sum(b => b.Dto.DurationMinutes * 60L);
            var wait = (int)Math.Max(0, arrival - prevDeparture - leg - breakTime);
            var w = windows[node - 1];
            var late = w.Count > 0 && !w.Any(x => arrival >= x.Start && arrival <= x.End);
            planned.Add(new PlannedStopDto(s.Id, seq++, (int)arrival, (int)(arrival + dwell[node]), leg, legM, prevId, zoneOf[node - 1], late, wait));
            totalMeters += legM;
            totalDrive += leg;
            prevNode = node;
            prevDeparture = arrival + dwell[node];
            prevId = s.Id;
        }
        var endLeg = (int)Travel(prevNode, endNode);
        var endLegM = req.EndMode == "open" ? 0 : m.Meters[prevNode, endNode];
        totalMeters += endLegM;
        totalDrive += endLeg;
        var endArrival = (int)solution.Min(time.CumulVar(idx));
        if (req.EndMode == "open") endArrival = (int)prevDeparture;

        var plannedBreaks = breaks.Select(b =>
            new PlannedBreakDto(b.Dto.Id, (int)b.Start, planned.LastOrDefault(ps => ps.DepartureSeconds <= b.Start)?.Id)).ToList();

        var lateCount = planned.Count(x => x.Late);
        if (lateCount > 0) warnings.Add($"{lateCount} stop{(lateCount == 1 ? "" : "s")} cannot be reached within the arrival window.");
        if (m.Estimated) warnings.Add("Road times were not available, so times are straight-line estimates.");

        GC.KeepAlive(timeCb);
        GC.KeepAlive(costCb);
        GC.KeepAlive(one);
        return new OptimizeResponse(planned, plannedBreaks, endArrival, endLeg, endLegM, totalMeters, totalDrive, m.Estimated, warnings);
    }

    /// <summary>The zone of each stop: the first zone (by order) whose loop contains it, or null.</summary>
    internal static Guid?[] AssignZones(OptimizeRequest req)
    {
        var zones = (req.Zones ?? []).Where(z => z.Polygon is { Count: >= 3 }).OrderBy(z => z.Order).ToList();
        return req.Stops.Select(s => zones.FirstOrDefault(z => Geo.InPolygon(s.Lat, s.Lng, z.Polygon))?.Id).ToArray();
    }

    /// <summary>
    /// The allowed 1-based positions of each stop. Groups, in route order: First pins, ASAP pins, then each zone in its
    /// order, then stops in no zone, then Last pins. Within a group the optimiser is free.
    /// </summary>
    internal static (int Lo, int Hi)[] RankRanges(List<OptStopDto> stops, Guid?[] zoneOf, List<ZoneDto> zones)
    {
        var zoneOrder = zones.OrderBy(z => z.Order).Select((z, i) => (z.Id, i)).ToDictionary(x => x.Id, x => x.i);
        int Group(int i) => (stops[i].OrderPin ?? "none") switch
        {
            "first" => 0,
            "asap" => 1,
            "last" => 4 + zoneOrder.Count,
            _ => zoneOf[i] is Guid z && zoneOrder.TryGetValue(z, out var k) ? 2 + k : 2 + zoneOrder.Count,
        };
        var groups = Enumerable.Range(0, stops.Count).Select(Group).ToArray();
        var sizes = groups.GroupBy(g => g).ToDictionary(g => g.Key, g => g.Count());
        var result = new (int, int)[stops.Count];
        for (var i = 0; i < stops.Count; i++)
        {
            var before = sizes.Where(kv => kv.Key < groups[i]).Sum(kv => kv.Value);
            result[i] = (before + 1, before + sizes[groups[i]]);
        }
        return result;
    }
}
