namespace RouteOptimizer.Application.Geocoding;

using System.Text.RegularExpressions;
using RouteOptimizer.Domain.Addresses;

/// <summary>
/// Orders candidates for a typed Australian street address. The search engine treats every word alike, so
/// "54 Hill Street" also finds 54 Nowranie Street in Summer Hill; here the typed street has to be the result's street.
/// A street that matches but has no such number on the map keeps the typed number and stays approximate.
/// </summary>
public static partial class AuStreetRanker
{
    private static readonly Dictionary<string, string> Types = new()
    {
        ["st"] = "street", ["rd"] = "road", ["ave"] = "avenue", ["av"] = "avenue", ["dr"] = "drive", ["drv"] = "drive", ["ct"] = "court",
        ["crt"] = "court", ["pl"] = "place", ["cres"] = "crescent", ["cr"] = "crescent", ["pde"] = "parade", ["hwy"] = "highway", ["ln"] = "lane",
        ["tce"] = "terrace", ["cl"] = "close", ["bvd"] = "boulevard", ["blvd"] = "boulevard", ["cct"] = "circuit", ["gr"] = "grove", ["gv"] = "grove",
        ["sq"] = "square", ["esp"] = "esplanade", ["mt"] = "mount",
    };

    public static IEnumerable<GeocodeCandidate> Rank(AuStreetQuery q, IEnumerable<GeocodeCandidate> found)
    {
        var ranked = found.Select((c, i) => (c, i, tier: Tier(q, c))).OrderBy(x => x.tier)
            .ThenBy(x => x.tier is 1 or 3 or 5 && x.c.Precision == Precisions.House ? 1 : 0) // the street itself before a neighbour on it
            .ThenBy(x => x.i).ToList();
        var streets = new HashSet<string>();
        foreach (var (c, _, tier) in ranked)
        {
            var place = $"{Norm(c.Street)}|{Norm(c.Address.Locality)}|{Norm(c.Address.City)}|{Norm(c.Address.Region)}";
            switch (tier)
            {
                case 0 or 2 or 4:
                    streets.Add(place);
                    yield return WithNumber(c, q);
                    break;
                case 1 or 3 or 5:
                    if (streets.Add(place)) yield return OnStreet(c, q);
                    break;
                default:
                    yield return c;
                    break;
            }
        }
    }

    // Even: the number is on the map. Odd: only the street is. 0-1: the typed suburb (or none typed). 2-3: the typed
    // name is the wider city ("Melbourne" for Thornbury). 4-5: somewhere else. 6: another street.
    private const int Other = 6;

    private static int Tier(AuStreetQuery q, GeocodeCandidate c)
    {
        if (c.Street.Length == 0) return Other;
        var typed = Words(q.Street);
        var street = Words(c.Street);
        var n = 0;
        while (n < typed.Count && n < street.Count && (typed[n] == street[n] || (n == typed.Count - 1 && street[n].StartsWith(typed[n], StringComparison.Ordinal)))) n++;
        // Either the whole street was typed, or typing stopped part-way through it ("54 hill").
        if (n == 0 || (n < street.Count && n < typed.Count)) return Other;
        var a = c.Address;
        var near = Words($"{a.Locality} {a.Region} {AddressFormatter.AuState(a.Region)} {a.Postcode}");
        var city = Words(a.City);
        bool In(string w, List<string> names) => names.Any(x => x.StartsWith(w, StringComparison.Ordinal));
        var place = typed.Skip(n).All(w => In(w, near)) ? 0 : typed.Skip(n).All(w => In(w, near) || In(w, city)) ? 2 : 4;
        return place + (SameNumber(q, c.HouseNumber) ? 0 : 1);
    }

    private static bool SameNumber(AuStreetQuery q, string mapped)
    {
        if (Numbered().IsMatch(mapped)) return false; // "Shop 1" is not number 1
        foreach (var one in mapped.ToUpperInvariant().Split([' ', ',', ';'], StringSplitOptions.RemoveEmptyEntries))
        {
            if (one == q.Number) return true;
            if (one.Contains('/')) continue; // another unit
            if (one == q.House) return true;
            // "10-14" covers 12 (the same side of the street).
            var m = Range().Match(one);
            if (m.Success && int.TryParse(q.House, out var h) && int.Parse(m.Groups[1].Value) is var lo && int.Parse(m.Groups[2].Value) is var hi && h >= lo && h <= hi && (h - lo) % 2 == 0)
                return true;
        }
        return false;
    }

    private static GeocodeCandidate WithNumber(GeocodeCandidate c, AuStreetQuery q) => Relabel(c, q, c.Address.Line2);

    // A neighbour's name or a cycleway's label says nothing about the typed address, so only the street is kept.
    private static GeocodeCandidate OnStreet(GeocodeCandidate c, AuStreetQuery q) => Relabel(c, q, "") with { Name = null, Precision = Precisions.Street };

    private static GeocodeCandidate Relabel(GeocodeCandidate c, AuStreetQuery q, string line2)
    {
        var a = c.Address;
        var b = new Address
        {
            Line1 = $"{q.Number} {c.Street}", Line2 = line2, Locality = a.Locality, City = a.City, Region = a.Region, Postcode = a.Postcode, CountryCode = a.CountryCode,
        };
        return c with { Address = b, Label = AddressFormatter.SingleLine(b) };
    }

    private static List<string> Words(string s) =>
        [.. Split().Split(s.ToLowerInvariant().Replace("'", "")).Where(w => w.Length > 0).Select((w, i) => i > 0 && Types.TryGetValue(w, out var full) ? full : w)];

    private static string Norm(string s) => string.Join(' ', Words(s));

    [GeneratedRegex(@"[^\p{L}\p{N}]+")]
    private static partial Regex Split();

    [GeneratedRegex(@"^\s*\p{L}{2,}")]
    private static partial Regex Numbered();

    [GeneratedRegex(@"^(\d{1,5})[A-Z]?-(\d{1,5})[A-Z]?$")]
    private static partial Regex Range();
}
