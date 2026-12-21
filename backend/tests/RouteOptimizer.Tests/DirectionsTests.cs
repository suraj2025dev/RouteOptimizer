namespace RouteOptimizer.Tests;

using System.Text.Json;
using RouteOptimizer.Application.Navigation;
using RouteOptimizer.Infrastructure.Routing;
using Xunit;

public class DirectionsTests
{
    [Fact]
    public void Decodes_polyline6()
    {
        // Google's precision-5 sample read at precision 6: every value is a tenth of the documented one.
        var pts = Polyline6.Decode("_p~iF~ps|U_ulLnnqC_mqNvxq`@");
        Assert.Equal(3, pts.Count);
        Assert.Equal(3.85, pts[0][0], 6); Assert.Equal(-12.02, pts[0][1], 6);
        Assert.Equal(4.07, pts[1][0], 6); Assert.Equal(-12.095, pts[1][1], 6);
        Assert.Equal(4.3252, pts[2][0], 6); Assert.Equal(-12.6453, pts[2][1], 6);
    }

    [Fact]
    public void Parses_valhalla_route()
    {
        var json = """
        {"trip":{"legs":[{"shape":"_p~iF~ps|U_ulLnnqC_mqNvxq`@","maneuvers":[
          {"type":1,"instruction":"Drive north on King Street.","verbal_pre_transition_instruction":"Drive north on King Street.","length":0.5,"time":60,"begin_shape_index":0,"end_shape_index":1,"street_names":["King Street"]},
          {"type":4,"instruction":"You have arrived at your destination.","length":0,"time":0,"begin_shape_index":2,"end_shape_index":2}
        ]}]}}
        """;
        var r = ValhallaDirectionsProvider.Parse(JsonDocument.Parse(json).RootElement);
        Assert.Equal(3, r.Shape.Count);
        Assert.Equal(500, r.DistanceMeters, 3);
        Assert.Equal(60, r.DurationSeconds, 3);
        Assert.Equal("King Street", r.Maneuvers[0].StreetNames[0]);
        Assert.Empty(r.Maneuvers[1].StreetNames);
        Assert.Equal(2, r.Maneuvers[1].BeginShapeIndex);
    }
}
