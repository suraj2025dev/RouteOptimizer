namespace RouteOptimizer.Infrastructure.Import;

using System.Text;
using ExcelDataReader;
using RouteOptimizer.Application.Common;
using UglyToad.PdfPig;
using UglyToad.PdfPig.Content;

public sealed record ParsedTable(List<List<string>> Rows, bool Truncated, string Kind);

/// <summary>
/// Turns a manifest file into rows of cells for the app's column-mapping screen. Excel (.xlsx and old .xls) is read
/// cell by cell from the first sheet. A PDF has no real table, so words are grouped into lines by their height on the
/// page and split into cells where there is a wide gap, which matches how courier manifests are usually printed.
/// Nothing is stored: the file is read in memory and dropped.
/// </summary>
public static class TableFileParser
{
    public const int MaxBytes = 10 * 1024 * 1024;
    public const int MaxRows = 2000;
    public const int MaxColumns = 40;

    static TableFileParser() => Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);

    public static ParsedTable Parse(string fileName, byte[] data)
    {
        if (data.Length > MaxBytes) throw AppError.Validation("The file is bigger than 10 MB.");
        var ext = Path.GetExtension(fileName).ToLowerInvariant();
        try
        {
            return ext switch
            {
                ".xlsx" or ".xls" => Excel(data),
                ".pdf" => Pdf(data),
                ".csv" or ".txt" => Csv(data),
                _ => throw AppError.Validation("Use a .csv, .xlsx, .xls or .pdf file."),
            };
        }
        catch (AppError) { throw; }
        catch (Exception ex) when (ex is InvalidOperationException or FormatException or IOException or ArgumentException or NotSupportedException
                                       or ExcelDataReader.Exceptions.ExcelReaderException or UglyToad.PdfPig.Core.PdfDocumentFormatException)
        {
            throw AppError.Validation(ext == ".pdf"
                ? "This PDF could not be read. It may be password-protected or a scanned image: take a photo of it instead."
                : "This file could not be read. It may be password-protected or damaged.");
        }
    }

    private static ParsedTable Excel(byte[] data)
    {
        using var ms = new MemoryStream(data);
        using var reader = ExcelReaderFactory.CreateReader(ms);
        var rows = new List<List<string>>();
        var truncated = false;
        while (reader.Read())
        {
            if (rows.Count >= MaxRows) { truncated = true; break; }
            var row = new List<string>();
            for (var c = 0; c < Math.Min(reader.FieldCount, MaxColumns); c++)
            {
                var v = reader.GetValue(c);
                row.Add(v switch
                {
                    null => "",
                    DateTime d => d.TimeOfDay == TimeSpan.Zero ? d.ToString("yyyy-MM-dd") : d.ToString("HH:mm"),
                    double x when x == Math.Floor(x) && Math.Abs(x) < 1e15 => ((long)x).ToString(),
                    _ => Convert.ToString(v, System.Globalization.CultureInfo.InvariantCulture)?.Trim() ?? "",
                });
            }
            rows.Add(row);
        }
        return new ParsedTable(Trim(rows), truncated, "excel");
    }

    private static ParsedTable Csv(byte[] data)
    {
        var text = Encoding.UTF8.GetString(data).TrimStart('\uFEFF');
        var delimiter = text.Split('\n').FirstOrDefault() is { } first && first.Count(c => c == ';') > first.Count(c => c == ',') ? ';' : ',';
        var rows = new List<List<string>>();
        var row = new List<string>();
        var cell = new StringBuilder();
        var quoted = false;
        for (var i = 0; i < text.Length; i++)
        {
            var ch = text[i];
            if (quoted)
            {
                if (ch == '"' && i + 1 < text.Length && text[i + 1] == '"') { cell.Append('"'); i++; }
                else if (ch == '"') quoted = false;
                else cell.Append(ch);
            }
            else if (ch == '"') quoted = true;
            else if (ch == delimiter) { row.Add(cell.ToString().Trim()); cell.Clear(); }
            else if (ch == '\n' || ch == '\r')
            {
                if (ch == '\r' && i + 1 < text.Length && text[i + 1] == '\n') i++;
                row.Add(cell.ToString().Trim()); cell.Clear();
                rows.Add(row); row = [];
                if (rows.Count >= MaxRows) return new ParsedTable(Trim(rows), true, "csv");
            }
            else cell.Append(ch);
        }
        if (cell.Length > 0 || row.Count > 0) { row.Add(cell.ToString().Trim()); rows.Add(row); }
        return new ParsedTable(Trim(rows), false, "csv");
    }

    private static ParsedTable Pdf(byte[] data)
    {
        using var doc = PdfDocument.Open(data);
        var rows = new List<List<string>>();
        foreach (var page in doc.GetPages())
        {
            var words = page.GetWords().Where(w => !string.IsNullOrWhiteSpace(w.Text)).ToList();
            if (words.Count == 0) continue;
            // Lines: words whose vertical centres are within half a word height of each other.
            var lines = new List<List<Word>>();
            foreach (var w in words.OrderByDescending(w => w.BoundingBox.Centroid.Y).ThenBy(w => w.BoundingBox.Left))
            {
                var line = lines.LastOrDefault();
                if (line is not null && Math.Abs(line[0].BoundingBox.Centroid.Y - w.BoundingBox.Centroid.Y) <= Math.Max(2, line[0].BoundingBox.Height * 0.5)) line.Add(w);
                else lines.Add([w]);
            }
            foreach (var line in lines)
            {
                var sorted = line.OrderBy(w => w.BoundingBox.Left).ToList();
                var avgChar = sorted.Average(w => w.BoundingBox.Width / Math.Max(1, w.Text.Length));
                var cells = new List<string>();
                var cur = new StringBuilder(sorted[0].Text);
                for (var i = 1; i < sorted.Count; i++)
                {
                    var gap = sorted[i].BoundingBox.Left - sorted[i - 1].BoundingBox.Right;
                    // A gap wider than about two spaces starts a new cell.
                    if (gap > avgChar * 1.2) { cells.Add(cur.ToString()); cur.Clear(); }
                    else cur.Append(' ');
                    cur.Append(sorted[i].Text);
                }
                cells.Add(cur.ToString());
                rows.Add(cells.Take(MaxColumns).ToList());
                if (rows.Count >= MaxRows) return new ParsedTable(rows, true, "pdf");
            }
        }
        if (rows.Count == 0) throw AppError.Validation("This PDF has no text (it is probably a scan). Take a photo of it instead.");
        return new ParsedTable(rows, false, "pdf");
    }

    /// <summary>Drops empty rows and trailing empty columns.</summary>
    private static List<List<string>> Trim(List<List<string>> rows)
    {
        var kept = rows.Where(r => r.Any(c => c.Length > 0)).ToList();
        var width = kept.Count == 0 ? 0 : kept.Max(r => r.FindLastIndex(c => c.Length > 0) + 1);
        return kept.Select(r => r.Take(width).Concat(Enumerable.Repeat("", Math.Max(0, width - r.Count))).ToList()).ToList();
    }
}
