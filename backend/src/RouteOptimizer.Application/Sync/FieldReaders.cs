namespace RouteOptimizer.Application.Sync;

using System.Globalization;
using System.Text.Json;
using System.Text.RegularExpressions;
using RouteOptimizer.Domain.Addresses;

internal static partial class FieldReaders
{
    public static string Str(JsonElement v, string field, int max, bool required = false)
    {
        if (v.ValueKind == JsonValueKind.Null && !required) return "";
        if (v.ValueKind != JsonValueKind.String) throw Bad(field, "must be text");
        var s = v.GetString()!.Trim();
        if (required && s.Length == 0) throw Bad(field, "is required");
        if (s.Length > max) throw Bad(field, $"must be at most {max} characters");
        return s;
    }

    public static string? NullableStr(JsonElement v, string field, int max)
    {
        if (v.ValueKind == JsonValueKind.Null) return null;
        var s = Str(v, field, max);
        return s.Length == 0 ? null : s;
    }

    public static string OneOf(JsonElement v, string field, string[] allowed)
    {
        if (v.ValueKind != JsonValueKind.String || !allowed.Contains(v.GetString())) throw Bad(field, $"must be one of: {string.Join(", ", allowed.Where(a => a.Length > 0))}");
        return v.GetString()!;
    }

    public static int Int(JsonElement v, string field, int min, int max)
    {
        if (v.ValueKind != JsonValueKind.Number || !v.TryGetInt32(out var i) || i < min || i > max) throw Bad(field, $"must be a whole number from {min} to {max}");
        return i;
    }

    public static int? NullableInt(JsonElement v, string field, int min, int max) =>
        v.ValueKind == JsonValueKind.Null ? null : Int(v, field, min, max);

    public static double? Coord(JsonElement v, string field, double limit)
    {
        if (v.ValueKind == JsonValueKind.Null) return null;
        if (v.ValueKind != JsonValueKind.Number || !v.TryGetDouble(out var d) || double.IsNaN(d) || Math.Abs(d) > limit) throw Bad(field, $"must be a number between -{limit} and {limit}");
        return Math.Round(d, 7);
    }

    public static Guid Id(JsonElement v, string field)
    {
        if (v.ValueKind != JsonValueKind.String || !Guid.TryParse(v.GetString(), out var g)) throw Bad(field, "must be an id");
        return g;
    }

    public static Guid? NullableId(JsonElement v, string field) => v.ValueKind == JsonValueKind.Null ? null : Id(v, field);

    public static DateOnly Date(JsonElement v, string field)
    {
        if (v.ValueKind != JsonValueKind.String || !DateOnly.TryParseExact(v.GetString(), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var d))
            throw Bad(field, "must be a date like 2026-12-31");
        return d;
    }

    public static string? Time(JsonElement v, string field)
    {
        if (v.ValueKind == JsonValueKind.Null) return null;
        if (v.ValueKind != JsonValueKind.String || !TimeRe().IsMatch(v.GetString()!)) throw Bad(field, "must be a time like 09:30");
        return v.GetString();
    }

    public static string Color(JsonElement v, string field)
    {
        if (v.ValueKind != JsonValueKind.String || !ColorRe().IsMatch(v.GetString()!)) throw Bad(field, "must be a colour like #1E88E5");
        return v.GetString()!.ToUpperInvariant();
    }

    /// <summary>Arrival windows "HH:mm-HH:mm", start before end, at most 4, no overlaps.</summary>
    public static List<string> Windows(JsonElement v, string field)
    {
        if (v.ValueKind == JsonValueKind.Null) return [];
        if (v.ValueKind != JsonValueKind.Array) throw Bad(field, "must be a list");
        var list = new List<(string Start, string End)>();
        foreach (var e in v.EnumerateArray())
        {
            var m = e.ValueKind == JsonValueKind.String ? WindowRe().Match(e.GetString()!) : Match.Empty;
            if (!m.Success) throw Bad(field, "each window must look like 09:00-11:00");
            var (s, en) = (m.Groups[1].Value, m.Groups[2].Value);
            if (string.CompareOrdinal(s, en) >= 0) throw Bad(field, "a window must end after it starts");
            list.Add((s, en));
        }
        if (list.Count > 4) throw Bad(field, "at most 4 windows");
        list.Sort((a, b) => string.CompareOrdinal(a.Start, b.Start));
        for (var i = 1; i < list.Count; i++)
            if (string.CompareOrdinal(list[i].Start, list[i - 1].End) < 0) throw Bad(field, "windows must not overlap");
        return list.Select(w => $"{w.Start}-{w.End}").ToList();
    }

    public static Address Addr(JsonElement v, string field)
    {
        if (v.ValueKind != JsonValueKind.Object) throw Bad(field, "must be an address object");
        string Part(string name, int max)
        {
            if (!v.TryGetProperty(name, out var p) || p.ValueKind == JsonValueKind.Null) return "";
            return Str(p, $"{field}.{name}", max);
        }
        var cc = Part("countryCode", 2).ToUpperInvariant();
        if (cc.Length != 0 && cc.Length != 2) throw Bad(field, "countryCode must be 2 letters");
        return new Address
        {
            Line1 = Part("line1", 200), Line2 = Part("line2", 200), Locality = Part("locality", 100),
            City = Part("city", 100), Region = Part("region", 100), Postcode = Part("postcode", 16), CountryCode = cc,
        };
    }

    public static FieldError Bad(string field, string what) => new("invalid_field", $"{field} {what}.");

    [GeneratedRegex(@"^([01]\d|2[0-3]):[0-5]\d$")] private static partial Regex TimeRe();
    [GeneratedRegex(@"^#[0-9A-Fa-f]{6}$")] private static partial Regex ColorRe();
    [GeneratedRegex(@"^((?:[01]\d|2[0-3]):[0-5]\d)-((?:[01]\d|2[0-3]):[0-5]\d|24:00)$")] private static partial Regex WindowRe();
}
