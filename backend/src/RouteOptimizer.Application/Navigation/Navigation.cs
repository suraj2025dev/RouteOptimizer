namespace RouteOptimizer.Application.Navigation;

using RouteOptimizer.Application.Optimization;

public sealed record DirectionsRequest(string CountryCode, PointDto From, PointDto To, double? Heading);

/// <summary>One turn. Shape indexes point into <see cref="DirectionsResponse.Shape"/>.</summary>
public sealed record ManeuverDto(
    int Type, string Instruction, string? VerbalPre, string? VerbalPost, double LengthMeters, double TimeSeconds,
    int BeginShapeIndex, int EndShapeIndex, IReadOnlyList<string> StreetNames);

/// <summary>Shape is [lat, lng] pairs.</summary>
public sealed record DirectionsResponse(IReadOnlyList<double[]> Shape, double DistanceMeters, double DurationSeconds, IReadOnlyList<ManeuverDto> Maneuvers);

public interface IDirectionsProvider
{
    /// <summary>Throws <see cref="DirectionsUnavailableException"/> when routing is down or no road connects the points.</summary>
    Task<DirectionsResponse> GetAsync(DirectionsRequest req, CancellationToken ct);
}

public sealed class DirectionsUnavailableException(string message) : Exception(message);

/// <summary>Valhalla's encoded polyline (precision 6) → [lat, lng] pairs.</summary>
public static class Polyline6
{
    public static List<double[]> Decode(string encoded)
    {
        var pts = new List<double[]>();
        int i = 0, lat = 0, lng = 0;
        while (i < encoded.Length)
        {
            lat += Next(encoded, ref i);
            lng += Next(encoded, ref i);
            pts.Add([lat / 1e6, lng / 1e6]);
        }
        return pts;
    }

    private static int Next(string s, ref int i)
    {
        int result = 0, shift = 0, b;
        do
        {
            b = s[i++] - 63;
            result |= (b & 0x1f) << shift;
            shift += 5;
        } while (b >= 0x20 && i < s.Length);
        return (result & 1) != 0 ? ~(result >> 1) : result >> 1;
    }
}
