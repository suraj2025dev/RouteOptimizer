namespace RouteOptimizer.Application.Optimization;

public static class Geo
{
    public static double HaversineMeters(double lat1, double lng1, double lat2, double lng2)
    {
        const double r = 6_371_000;
        double Rad(double d) => d * Math.PI / 180;
        var dLat = Rad(lat2 - lat1);
        var dLng = Rad(lng2 - lng1);
        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2) + Math.Cos(Rad(lat1)) * Math.Cos(Rad(lat2)) * Math.Sin(dLng / 2) * Math.Sin(dLng / 2);
        return 2 * r * Math.Asin(Math.Min(1, Math.Sqrt(a)));
    }

    /// <summary>Ray casting. Polygon points are [lat, lng].</summary>
    public static bool InPolygon(double lat, double lng, IReadOnlyList<double[]> poly)
    {
        var inside = false;
        for (int i = 0, j = poly.Count - 1; i < poly.Count; j = i++)
        {
            var (yi, xi) = (poly[i][0], poly[i][1]);
            var (yj, xj) = (poly[j][0], poly[j][1]);
            if ((yi > lat) != (yj > lat) && lng < (xj - xi) * (lat - yi) / (yj - yi) + xi) inside = !inside;
        }
        return inside;
    }

    public static int ParseHm(string hm)
    {
        var p = hm.Split(':');
        return int.Parse(p[0]) * 3600 + int.Parse(p[1]) * 60;
    }
}

/// <summary>Straight-line travel estimates, used when the road router is not available.</summary>
public static class StraightLineMatrix
{
    /// <summary>Road distance is about 1.35 × straight line in towns; average speed by country (km/h).</summary>
    public static TravelMatrix Build(IReadOnlyList<PointDto> pts, string countryCode)
    {
        var speedKmh = countryCode.Equals("AU", StringComparison.OrdinalIgnoreCase) ? 40.0 : 22.0;
        var n = pts.Count;
        var s = new int[n, n];
        var m = new int[n, n];
        for (var i = 0; i < n; i++)
            for (var j = 0; j < n; j++)
            {
                if (i == j) continue;
                var meters = Geo.HaversineMeters(pts[i].Lat, pts[i].Lng, pts[j].Lat, pts[j].Lng) * 1.35;
                m[i, j] = (int)Math.Round(meters);
                s[i, j] = (int)Math.Round(meters / (speedKmh * 1000 / 3600));
            }
        return new TravelMatrix(s, m, true);
    }
}
