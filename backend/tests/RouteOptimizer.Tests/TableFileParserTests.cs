namespace RouteOptimizer.Tests;

using System.Text;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Infrastructure.Import;

public class TableFileParserTests
{
    private static byte[] Fixture(string name) => File.ReadAllBytes(Path.Combine(AppContext.BaseDirectory, "Fixtures", name));

    [Fact]
    public void Excel_rows_skip_blank_lines_and_keep_numbers_whole()
    {
        var t = TableFileParser.Parse("manifest.xlsx", Fixture("manifest.xlsx"));
        Assert.Equal(5, t.Rows.Count);
        Assert.Equal(["Ref", "Name", "Address", "Suburb", "Postcode", "Phone"], t.Rows[0]);
        Assert.Equal("12 Smith St", t.Rows[1][2]);
        Assert.Equal("412345678", t.Rows[4][5]);
    }

    [Fact]
    public void Pdf_lines_are_split_into_cells_at_wide_gaps()
    {
        var t = TableFileParser.Parse("manifest.pdf", Fixture("manifest.pdf"));
        Assert.Equal(4, t.Rows.Count);
        Assert.Equal(["Ref", "Name", "Address", "Suburb", "Postcode", "Phone"], t.Rows[0]);
        Assert.Equal(["PKG-001", "Asha Rai", "12 Smith St", "Fitzroy", "3065", "0400 111 222"], t.Rows[1]);
        Assert.Equal("Brisbane City", t.Rows[2][3]);
    }

    [Fact]
    public void Csv_handles_quotes_semicolons_and_bom()
    {
        var csv = "\uFEFFref;address\r\n1;\"5 Queen St; Unit 2\"\r\n2;\"He said \"\"hi\"\"\"\n";
        var t = TableFileParser.Parse("x.csv", Encoding.UTF8.GetBytes(csv));
        Assert.Equal(3, t.Rows.Count);
        Assert.Equal("5 Queen St; Unit 2", t.Rows[1][1]);
        Assert.Equal("He said \"hi\"", t.Rows[2][1]);
    }

    [Fact]
    public void Bad_files_are_refused_with_a_clear_message()
    {
        Assert.Throws<AppError>(() => TableFileParser.Parse("x.docx", [1, 2, 3]));
        var e = Assert.Throws<AppError>(() => TableFileParser.Parse("x.pdf", Encoding.ASCII.GetBytes("not a pdf")));
        Assert.Contains("PDF", e.Message);
        Assert.Throws<AppError>(() => TableFileParser.Parse("x.xlsx", Encoding.ASCII.GetBytes("not excel")));
    }
}
