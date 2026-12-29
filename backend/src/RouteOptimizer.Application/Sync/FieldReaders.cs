namespace RouteOptimizer.Application.Sync;

using System.Globalization;
using System.Text.Json;
using System.Text.RegularExpressions;
using RouteOptimizer.Domain.Addresses;

internal static partial class FieldReaders
{
    /// <summary>
    /// The text of a JSON string without characters that cannot be stored: NUL (PostgreSQL refuses it) and half of a
    /// surrogate pair, such as an emoji cut in two (.NET refuses to read it). They are dropped rather than refused,
    /// because the driver cannot see them, and an error here would fail the whole upload on every retry.
    /// </summary>
    private static string Text(JsonElement v)
    {
        string s;
        try
        {
            s = v.GetString()!;
        }
        catch (InvalidOperationException)
        {
            var repaired = EscapeRe().Replace(v.GetRawText(), m => m.Groups["half"].Success ? "" : m.Value);
            s = JsonSerializer.Deserialize<string>(repaired)!;
        }
        return s.Replace("\0", "");
    }

    public static string Str(JsonElement v, string field, int max, bool required = false)
    {
        if (v.ValueKind == JsonValueKind.Null && !required) return "";
        if (v.ValueKind != JsonValueKind.String) throw Bad(field, "must be text");
        var s = Text(v).Trim();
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
        if (v.ValueKind != JsonValueKind.String || !allowed.Contains(Text(v))) throw Bad(field, $"must be one of: {string.Join(", ", allowed.Where(a => a.Length > 0))}");
        return Text(v);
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
        if (v.ValueKind != JsonValueKind.String || !Guid.TryParse(Text(v), out var g)) throw Bad(field, "must be an id");
        return g;
    }

    public static Guid? NullableId(JsonElement v, string field) => v.ValueKind == JsonValueKind.Null ? null : Id(v, field);

    public static DateOnly Date(JsonElement v, string field)
    {
        if (v.ValueKind != JsonValueKind.String || !DateOnly.TryParseExact(Text(v), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var d))
            throw Bad(field, "must be a date like 2026-12-31");
        return d;
    }

    public static string? Time(JsonElement v, string field)
    {
        if (v.ValueKind == JsonValueKind.Null) return null;
        if (v.ValueKind != JsonValueKind.String || !TimeRe().IsMatch(Text(v))) throw Bad(field, "must be a time like 09:30");
        return Text(v);
    }

    public static string Color(JsonElement v, string field)
    {
        if (v.ValueKind != JsonValueKind.String || !ColorRe().IsMatch(Text(v))) throw Bad(field, "must be a colour like #1E88E5");
        return Text(v).ToUpperInvariant();
    }

    /// <summary>Arrival windows "HH:mm-HH:mm", start before end, at most 4, no overlaps.</summary>
    public static List<string> Windows(JsonElement v, string field)
    {
        if (v.ValueKind == JsonValueKind.Null) return [];
        if (v.ValueKind != JsonValueKind.Array) throw Bad(field, "must be a list");
        var list = new List<(string Start, string End)>();
        foreach (var e in v.EnumerateArray())
        {
            var m = e.ValueKind == JsonValueKind.String ? WindowRe().Match(Text(e)) : Match.Empty;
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

    public static bool Bool(JsonElement v, string field) =>
        v.ValueKind switch { JsonValueKind.True => true, JsonValueKind.False => false, _ => throw Bad(field, "must be true or false") };

    public static List<Guid> IdList(JsonElement v, string field, int max)
    {
        if (v.ValueKind != JsonValueKind.Array) throw new FieldError("invalid_field", $"{field} must be a list.");
        var list = v.EnumerateArray().Select(x => Id(x, field)).Distinct().ToList();
        if (list.Count > max) throw new FieldError("invalid_field", $"{field} can have at most {max} items.");
        return list;
    }

    public static DateTimeOffset? Timestamp(JsonElement v, string field)
    {
        if (v.ValueKind == JsonValueKind.Null) return null;
        if (v.ValueKind != JsonValueKind.String || !DateTimeOffset.TryParse(Text(v), CultureInfo.InvariantCulture, DateTimeStyles.AssumeUniversal, out var t))
            throw Bad(field, "must be a timestamp");
        return t.ToUniversalTime();
    }

    /// <summary>Route breaks: at most 8, each with an id, 1-240 minutes and a window. Returns compact JSON.</summary>
    public static string Breaks(JsonElement v, string field)
    {
        if (v.ValueKind != JsonValueKind.Array) throw Bad(field, "must be a list");
        if (v.GetArrayLength() > 8) throw Bad(field, "has more than 8 breaks");
        var list = new List<Dictionary<string, object?>>();
        foreach (var b in v.EnumerateArray())
        {
            if (b.ValueKind != JsonValueKind.Object) throw Bad(field, "items must be objects");
            JsonElement P(string n) => b.TryGetProperty(n, out var x) ? x : default;
            var id = Id(P("id"), $"{field}.id");
            var mins = Int(P("durationMinutes"), $"{field}.durationMinutes", 1, 240);
            var ws = Time(P("windowStart"), $"{field}.windowStart") ?? throw Bad(field, "needs windowStart");
            var we = Time(P("windowEnd"), $"{field}.windowEnd") ?? throw Bad(field, "needs windowEnd");
            if (string.CompareOrdinal(we, ws) < 0) throw Bad(field, "window must end after it starts");
            var d = new Dictionary<string, object?> { ["id"] = id, ["durationMinutes"] = mins, ["windowStart"] = ws, ["windowEnd"] = we };
            if (P("plannedStart").ValueKind == JsonValueKind.Number) d["plannedStart"] = Int(P("plannedStart"), $"{field}.plannedStart", 0, 3 * 86_400);
            if (P("afterStopId").ValueKind == JsonValueKind.String) d["afterStopId"] = Id(P("afterStopId"), $"{field}.afterStopId");
            list.Add(d);
        }
        return JsonSerializer.Serialize(list);
    }

    /// <summary>Lasso zones: at most 20, each a loop of 3-500 [lat, lng] points. Returns compact JSON.</summary>
    public static string Zones(JsonElement v, string field)
    {
        if (v.ValueKind != JsonValueKind.Array) throw Bad(field, "must be a list");
        if (v.GetArrayLength() > 20) throw Bad(field, "has more than 20 zones");
        var list = new List<Dictionary<string, object?>>();
        foreach (var z in v.EnumerateArray())
        {
            if (z.ValueKind != JsonValueKind.Object) throw Bad(field, "items must be objects");
            JsonElement P(string n) => z.TryGetProperty(n, out var x) ? x : default;
            var poly = P("polygon");
            if (poly.ValueKind != JsonValueKind.Array || poly.GetArrayLength() is < 3 or > 500) throw Bad(field, "polygon must have 3 to 500 points");
            var pts = new List<double[]>();
            foreach (var pt in poly.EnumerateArray())
            {
                if (pt.ValueKind != JsonValueKind.Array || pt.GetArrayLength() != 2) throw Bad(field, "points must be [lat, lng]");
                pts.Add([Coord(pt[0], $"{field}.lat", 90) ?? 0, Coord(pt[1], $"{field}.lng", 180) ?? 0]);
            }
            list.Add(new Dictionary<string, object?>
            {
                ["id"] = Id(P("id"), $"{field}.id"),
                ["name"] = Str(P("name"), $"{field}.name", 40),
                ["color"] = P("color").ValueKind == JsonValueKind.String ? Color(P("color"), $"{field}.color") : "#8E24AA",
                ["order"] = Int(P("order"), $"{field}.order", 0, 1000),
                ["polygon"] = pts,
            });
        }
        return JsonSerializer.Serialize(list);
    }

    /// <summary>Import mapping: stop field → column index (0-99).</summary>
    public static string Mapping(JsonElement v, string field, string[] allowedKeys)
    {
        if (v.ValueKind != JsonValueKind.Object) throw Bad(field, "must be an object");
        var d = new Dictionary<string, int>();
        foreach (var p in v.EnumerateObject())
        {
            if (!allowedKeys.Contains(p.Name)) throw Bad(field, $"has unknown key {p.Name}");
            d[p.Name] = Int(p.Value, $"{field}.{p.Name}", 0, 99);
        }
        return JsonSerializer.Serialize(d);
    }

    public static FieldError Bad(string field, string what) => new("invalid_field", $"{field} {what}.");

    // Tried in this order: a whole surrogate pair, half of one, any other escape (so an escaped backslash is skipped).
    [GeneratedRegex(@"\\u[dD][89abAB][0-9a-fA-F]{2}\\u[dD][c-fC-F][0-9a-fA-F]{2}|(?<half>\\u[dD][89a-fA-F][0-9a-fA-F]{2})|\\.")] private static partial Regex EscapeRe();
    [GeneratedRegex(@"^([01]\d|2[0-3]):[0-5]\d$")] private static partial Regex TimeRe();
    [GeneratedRegex(@"^#[0-9A-Fa-f]{6}$")] private static partial Regex ColorRe();
    [GeneratedRegex(@"^((?:[01]\d|2[0-3]):[0-5]\d)-((?:[01]\d|2[0-3]):[0-5]\d|24:00)$")] private static partial Regex WindowRe();
}
