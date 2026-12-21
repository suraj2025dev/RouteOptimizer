namespace RouteOptimizer.Domain.Addresses;

using System.Text.RegularExpressions;

/// <summary>
/// Renders an address as short lines a driver can scan at a glance: the street line first and bold in the app,
/// then the rest. The same rules are implemented in the app (lib/core/address/address_formatter.dart); both are
/// tested against contracts/address-format-vectors.json so they cannot drift apart.
/// </summary>
public static partial class AddressFormatter
{
    public static IReadOnlyList<string> Lines(Address a)
    {
        var line1 = Clean(a.Line1);
        var line2 = Clean(a.Line2);
        var locality = Clean(a.Locality);
        var city = Clean(a.City);
        var region = Clean(a.Region);
        var postcode = Clean(a.Postcode);
        var lines = new List<string>();

        switch (Clean(a.CountryCode).ToUpperInvariant())
        {
            case "AU":
                // Australia Post style: street line, then "SUBURB STATE POSTCODE".
                Add(lines, line1);
                Add(lines, line2);
                var suburb = locality.Length > 0 ? locality : city;
                Add(lines, Join(" ", suburb.ToUpperInvariant(), AuState(region), postcode));
                break;
            default:
                // Nepal (and fallback): street or tole, landmark, "Neighbourhood, Municipality", "District Postcode".
                Add(lines, line1);
                Add(lines, line2);
                Add(lines, Join(", ", locality, SameText(locality, city) ? "" : city));
                Add(lines, Join(" ", region, postcode));
                break;
        }

        return lines.Count > 0 ? lines : [""];
    }

    /// <summary>One line, comma-separated, for lists that have room for a single row.</summary>
    public static string SingleLine(Address a) => string.Join(", ", Lines(a).Where(l => l.Length > 0));

    private static readonly Dictionary<string, string> AuStates = new(StringComparer.OrdinalIgnoreCase)
    {
        ["New South Wales"] = "NSW", ["Victoria"] = "VIC", ["Queensland"] = "QLD", ["Western Australia"] = "WA",
        ["South Australia"] = "SA", ["Tasmania"] = "TAS", ["Australian Capital Territory"] = "ACT",
        ["Northern Territory"] = "NT",
    };

    private static string AuState(string region) => AuStates.TryGetValue(region, out var s) ? s : region.ToUpperInvariant();

    private static bool SameText(string a, string b) => string.Equals(a, b, StringComparison.OrdinalIgnoreCase);

    private static string Clean(string? s) => s is null ? "" : Spaces().Replace(s.Trim(), " ");

    private static string Join(string sep, params string[] parts) => string.Join(sep, parts.Where(p => p.Length > 0));

    private static void Add(List<string> lines, string s)
    {
        if (s.Length > 0) lines.Add(s);
    }

    [GeneratedRegex(@"\s+")]
    private static partial Regex Spaces();
}
