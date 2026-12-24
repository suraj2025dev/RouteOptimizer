namespace RouteOptimizer.Tests;

using RouteOptimizer.Application.Geocoding;
using RouteOptimizer.Domain.Addresses;

public class AuStreetSearchTests
{
    [Theory]
    [InlineData("1/54 hill", "1", "54", "hill")]
    [InlineData("Unit 1/54 Hill St", "1", "54", "Hill St")]
    [InlineData("unit 3b, 200 Collins St Melbourne", "3B", "200", "Collins St Melbourne")]
    [InlineData("apt 12 10 - 14 King St", "12", "10-14", "King St")]
    [InlineData("12a King St", "", "12A", "King St")]
    public void Reads_unit_number_and_street(string text, string unit, string house, string street) =>
        Assert.Equal(new AuStreetQuery(unit, house, street), AuStreetQuery.Parse(text));

    [Theory]
    [InlineData("westfield parramatta")]
    [InlineData("2042")]
    [InlineData("1/54")]
    public void Leaves_other_searches_alone(string text) => Assert.Null(AuStreetQuery.Parse(text));

    private static GeocodeCandidate C(string number, string street, string suburb, string city = "Sydney", string name = "") =>
        new(new Address { Line1 = $"{number} {street}".Trim(), Line2 = name, Locality = suburb, City = city, Region = "New South Wales", CountryCode = "AU" },
            -33, 151, number.Length > 0 ? Precisions.House : Precisions.Street, "", name.Length > 0 ? name : null, "test") { HouseNumber = number, Street = street };

    private static List<(string Line1, string Suburb, string Status)> Rank(string text, params GeocodeCandidate[] found) =>
        [.. AuStreetRanker.Rank(AuStreetQuery.Parse(text)!, found).Select(c => (c.Address.Line1, c.Address.Locality, c.LocationStatus))];

    [Fact]
    public void The_typed_street_comes_before_suburbs_of_the_same_name()
    {
        var r = Rank("1/54 hill st", C("54", "Nowranie Street", "Summer Hill"), C("54", "Castle Hill Road", "West Pennant Hills"), C("54", "Hill Street", "Uralla"));
        Assert.Equal(("1/54 Hill Street", "Uralla", "exact"), r[0]);
        Assert.Equal("54 Nowranie Street", r[1].Line1); // others stay as found
    }

    [Fact]
    public void A_number_missing_from_the_map_keeps_what_was_typed_and_asks_for_the_pin()
    {
        var r = AuStreetRanker.Rank(AuStreetQuery.Parse("12 King Street Newtown")!, [C("120", "King Street", "Newtown", name: "Hanoi On King"), C("", "King Street", "Newtown")]).ToList();
        var only = Assert.Single(r);
        Assert.Equal("12 King Street", only.Address.Line1);
        Assert.Equal("", only.Address.Line2);
        Assert.Equal("approximate", only.LocationStatus);
    }

    [Fact]
    public void The_suburb_beats_the_wider_city_of_the_same_name()
    {
        var r = Rank("200 collins st melbourne", C("200", "Collins Street", "Thornbury", "Melbourne"), C("", "Collins Street", "Melbourne", "Melbourne"));
        Assert.Equal([("200 Collins Street", "Melbourne", "approximate"), ("200 Collins Street", "Thornbury", "exact")], r);
    }

    [Theory]
    [InlineData("10-14", "exact")]
    [InlineData("11-15", "approximate")] // the other side of the street
    [InlineData("Shop 12", "approximate")]
    [InlineData("3/12", "approximate")] // another unit
    [InlineData("1/12", "exact")]
    public void Matches_ranges_and_units(string mapped, string status) =>
        Assert.Equal(("1/12 King Street", "Newtown", status), Assert.Single(Rank("1/12 king st newtown", C(mapped, "King Street", "Newtown"))));
}
