namespace RouteOptimizer.Domain.Addresses;

using System.Text.RegularExpressions;

/// <summary>
/// Reads the start of an Australian address as typed: "1/54 Hill St", "Unit 1, 54 Hill St" or "54 Hill St".
/// OpenStreetMap mostly knows the building (54), not the unit (1), so the search runs without the unit and the
/// typed number is put back on the result.
/// </summary>
/// <param name="Unit">Unit as typed ("1", "3B"), or empty.</param>
/// <param name="House">Street number ("54", "12A", "10-14").</param>
/// <param name="Street">Everything after the number.</param>
public sealed partial record AuStreetQuery(string Unit, string House, string Street)
{
    private const string Kind = "(?:unit|u|apartment|apt|flat|shop|suite|ste|villa|townhouse)";
    private const string Id = "(?<unit>[0-9]{1,5}[a-z]?|[a-z][0-9]{1,4})";
    private const string Rest = @"(?<house>[0-9]{1,5}[a-z]?(?:\s*-\s*[0-9]{1,5}[a-z]?)?)\s+(?<street>[^\s].*)$";

    // "1/54 Hill", "Unit 1/54 Hill", "1 / 54 Hill"
    [GeneratedRegex(@"^(?:" + Kind + @"\.?\s*)?" + Id + @"\s*/\s*" + Rest, RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex Slash();

    // "Unit 1, 54 Hill", "Apt 3B 54 Hill"
    [GeneratedRegex("^" + Kind + @"\.?\s*" + Id + @"[\s,]+" + Rest, RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex Worded();

    // "54 Hill"
    [GeneratedRegex("^" + Rest, RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex Plain();

    /// <summary>The address without its unit, which is what the map data can match.</summary>
    public string WithoutUnit => $"{House} {Street}";

    /// <summary>The number the way it is written on a parcel: "1/54", or "54" without a unit.</summary>
    public string Number => Unit.Length > 0 ? $"{Unit}/{House}" : House;

    public static AuStreetQuery? Parse(string text)
    {
        foreach (var re in new[] { Slash(), Worded(), Plain() })
        {
            var m = re.Match(text.Trim());
            if (m.Success)
                return new AuStreetQuery(m.Groups["unit"].Value.ToUpperInvariant(), string.Concat(m.Groups["house"].Value.Where(c => c != ' ')).ToUpperInvariant(), m.Groups["street"].Value.Trim());
        }
        return null;
    }
}
