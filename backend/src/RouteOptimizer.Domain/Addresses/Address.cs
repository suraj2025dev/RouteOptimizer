namespace RouteOptimizer.Domain.Addresses;

/// <summary>
/// A structured postal address. Line1 is the street line (house number and street, or the tole in Nepal),
/// Line2 a unit/building/landmark, Locality the suburb (AU) or neighbourhood/ward (NP), City the municipality,
/// Region the state (AU) or district/province (NP).
/// </summary>
public sealed record Address
{
    public string Line1 { get; init; } = "";
    public string Line2 { get; init; } = "";
    public string Locality { get; init; } = "";
    public string City { get; init; } = "";
    public string Region { get; init; } = "";
    public string Postcode { get; init; } = "";
    public string CountryCode { get; init; } = "";

    public bool IsEmpty =>
        string.IsNullOrWhiteSpace(Line1) && string.IsNullOrWhiteSpace(Line2) && string.IsNullOrWhiteSpace(Locality) &&
        string.IsNullOrWhiteSpace(City) && string.IsNullOrWhiteSpace(Region) && string.IsNullOrWhiteSpace(Postcode);
}
