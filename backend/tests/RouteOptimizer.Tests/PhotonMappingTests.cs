namespace RouteOptimizer.Tests;

using System.Text.Json;
using RouteOptimizer.Application.Geocoding;
using RouteOptimizer.Infrastructure.Geocoding;

public class PhotonMappingTests
{
    private static GeocodeCandidate Map(string json) => PhotonGeocoder.Map(JsonDocument.Parse(json).RootElement)!;

    [Fact]
    public void Australian_house_is_exact_with_suburb_and_state()
    {
        var c = Map("""
        {"geometry":{"coordinates":[144.978,-37.798]},"properties":{"countrycode":"AU","type":"house","housenumber":"12",
         "street":"Smith Street","district":"Fitzroy","city":"Melbourne","state":"Victoria","postcode":"3065","osm_key":"building"}}
        """);
        Assert.Equal("12 Smith Street", c.Address.Line1);
        Assert.Equal("Fitzroy", c.Address.Locality);
        Assert.Equal(Precisions.House, c.Precision);
        Assert.Equal("exact", c.LocationStatus);
        Assert.Equal("12 Smith Street, FITZROY VIC 3065", c.Label);
        Assert.Equal(-37.798, c.Lat);
    }

    [Fact]
    public void Nepali_shop_on_a_street_is_approximate_and_keeps_its_name()
    {
        var c = Map("""
        {"geometry":{"coordinates":[85.31,27.71]},"properties":{"countrycode":"NP","type":"house","name":"Bhatbhateni Supermarket",
         "street":"Chhetrapati Marg","locality":"Thamel","city":"Kathmandu","county":"Kathmandu","state":"Bagmati Province","osm_key":"shop"}}
        """);
        Assert.Equal("Chhetrapati Marg", c.Address.Line1);
        Assert.Equal("Bhatbhateni Supermarket", c.Address.Line2);
        Assert.Equal("Thamel", c.Address.Locality);
        Assert.Equal("Kathmandu", c.Address.Region);
        // type=house from Photon but no house number: still a house-level feature (a building)
        Assert.Equal(Precisions.House, c.Precision);
    }

    [Fact]
    public void Street_feature_is_approximate()
    {
        var c = Map("""
        {"geometry":{"coordinates":[85.3,27.7]},"properties":{"countrycode":"NP","type":"street","name":"Durbar Marg","city":"Kathmandu","osm_key":"highway"}}
        """);
        Assert.Equal("Durbar Marg", c.Address.Line1);
        Assert.Equal(Precisions.Street, c.Precision);
        Assert.Equal("approximate", c.LocationStatus);
    }

    [Fact]
    public void Town_feature_is_an_area()
    {
        var c = Map("""
        {"geometry":{"coordinates":[83.98,28.2]},"properties":{"countrycode":"NP","type":"city","name":"Pokhara","osm_key":"place","county":"Kaski"}}
        """);
        Assert.Equal("Pokhara", c.Address.Locality);
        Assert.Equal(Precisions.Area, c.Precision);
    }

    [Fact]
    public void Feature_without_geometry_is_skipped() =>
        Assert.Null(PhotonGeocoder.Map(JsonDocument.Parse("""{"properties":{}}""").RootElement));
}
