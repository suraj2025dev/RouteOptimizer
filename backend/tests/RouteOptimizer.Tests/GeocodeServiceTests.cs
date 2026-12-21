namespace RouteOptimizer.Tests;

using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Geocoding;
using RouteOptimizer.Domain.Addresses;

public class GeocodeServiceTests
{
    private sealed class FakeGeocoder(params GeocodeCandidate[] items) : IGeocoder
    {
        public GeocodeQuery? Last;
        public Task<IReadOnlyList<GeocodeCandidate>> SearchAsync(GeocodeQuery q, CancellationToken ct) { Last = q; return Task.FromResult<IReadOnlyList<GeocodeCandidate>>(items); }
        public Task<GeocodeCandidate?> ReverseAsync(double lat, double lng, string cc, string lang, CancellationToken ct) => Task.FromResult(items.FirstOrDefault());
    }

    private static GeocodeCandidate C(string line1, string cc, string precision, double lat = 1) =>
        new(new Address { Line1 = line1, CountryCode = cc }, lat, 2, precision, line1, null, "test");

    [Fact]
    public async Task Drops_other_countries_and_puts_houses_first()
    {
        var g = new FakeGeocoder(C("Street A", "AU", Precisions.Street), C("Area", "AU", Precisions.Area, 3), C("Other", "NZ", Precisions.House), C("12 House", "AU", Precisions.House, 4));
        var r = await new GeocodeService(g).SearchAsync("abc", "AU", null, null, 5, null, default);
        Assert.Equal(["12 House", "Street A", "Area"], r.Select(x => x.Label));
        Assert.Equal("exact", r[0].LocationStatus);
        Assert.Equal("approximate", r[1].LocationStatus);
    }

    [Fact]
    public async Task Short_text_does_not_call_the_geocoder()
    {
        var g = new FakeGeocoder();
        Assert.Empty(await new GeocodeService(g).SearchAsync(" a ", "NP", null, null, 5, null, default));
        Assert.Null(g.Last);
    }

    [Fact]
    public async Task Unsupported_country_is_refused() =>
        await Assert.ThrowsAsync<AppError>(() => new GeocodeService(new FakeGeocoder()).SearchAsync("abc", "US", null, null, 5, null, default));

    [Fact]
    public async Task Reverse_keeps_the_pin_and_is_exact()
    {
        var g = new FakeGeocoder(C("Durbar Marg", "NP", Precisions.Street, 9));
        var r = await new GeocodeService(g).ReverseAsync(27.7, 85.3, "NP", null, default);
        Assert.Equal(27.7, r!.Lat);
        Assert.Equal("exact", r.LocationStatus);
    }
}
