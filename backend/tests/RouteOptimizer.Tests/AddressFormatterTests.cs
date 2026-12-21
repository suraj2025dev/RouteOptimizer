namespace RouteOptimizer.Tests;

using System.Text.Json;
using RouteOptimizer.Domain.Addresses;

public class AddressFormatterTests
{
    public static IEnumerable<object[]> Cases()
    {
        var path = Path.Combine(AppContext.BaseDirectory, "address-format-vectors.json");
        using var doc = JsonDocument.Parse(File.ReadAllText(path));
        foreach (var c in doc.RootElement.GetProperty("cases").EnumerateArray())
            yield return [c.GetProperty("name").GetString()!, c.GetRawText()];
    }

    [Theory]
    [MemberData(nameof(Cases))]
    public void Matches_shared_vectors(string name, string json)
    {
        using var doc = JsonDocument.Parse(json);
        var a = doc.RootElement.GetProperty("address");
        string P(string n) => a.TryGetProperty(n, out var v) ? v.GetString()! : "";
        var address = new Address
        {
            Line1 = P("line1"), Line2 = P("line2"), Locality = P("locality"), City = P("city"),
            Region = P("region"), Postcode = P("postcode"), CountryCode = P("countryCode"),
        };
        var expected = doc.RootElement.GetProperty("lines").EnumerateArray().Select(x => x.GetString()).ToList();
        Assert.True(expected.SequenceEqual(AddressFormatter.Lines(address)), name);
        Assert.Equal(doc.RootElement.GetProperty("single").GetString(), AddressFormatter.SingleLine(address));
    }
}
