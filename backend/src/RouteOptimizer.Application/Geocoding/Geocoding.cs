namespace RouteOptimizer.Application.Geocoding;

using RouteOptimizer.Domain.Addresses;
using RouteOptimizer.Domain.Entities;

/// <summary>How precisely a candidate matches: a house, only a street, or only an area (suburb, town, district).</summary>
public static class Precisions
{
    public const string House = "house";
    public const string Street = "street";
    public const string Area = "area";
}

public sealed record GeocodeCandidate(
    Address Address, double Lat, double Lng, string Precision, string Label, string? Name, string Source)
{
    /// <summary>The number and street on their own (Address.Line1 joins them), when the geocoder gives them.</summary>
    public string HouseNumber { get; init; } = "";
    public string Street { get; init; } = "";

    /// <summary>
    /// Only a house-level match is trusted as exact. A street or area match is marked approximate so the app asks the
    /// driver to confirm the pin (common in Nepal, where few houses are numbered in OpenStreetMap).
    /// </summary>
    public string LocationStatus => Precision == Precisions.House ? LocationStatuses.Exact : LocationStatuses.Approximate;
}

public sealed record GeocodeQuery(string Text, string CountryCode, double? BiasLat, double? BiasLng, int Limit, string Language);

/// <summary>One geocoding backend for one country (for example a Photon instance holding Nepal's data).</summary>
public interface IGeocoder
{
    Task<IReadOnlyList<GeocodeCandidate>> SearchAsync(GeocodeQuery q, CancellationToken ct);
    Task<GeocodeCandidate?> ReverseAsync(double lat, double lng, string countryCode, string language, CancellationToken ct);
}

public sealed class GeocodeUnavailableException(string message) : Exception(message);
