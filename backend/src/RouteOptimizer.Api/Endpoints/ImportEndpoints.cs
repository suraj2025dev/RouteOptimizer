namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Application.Common;
using RouteOptimizer.Infrastructure.Import;

public static class ImportEndpoints
{
    public static void MapImport(this IEndpointRouteBuilder app)
    {
        // Reads an Excel or PDF manifest into rows; the phone does the column mapping. Nothing is kept on the server.
        app.MapPost("/v1/import/parse", async (HttpRequest req, CancellationToken ct) =>
        {
            if (!req.HasFormContentType) throw AppError.Validation("Send the file as multipart/form-data.");
            var form = await req.ReadFormAsync(ct);
            var file = form.Files.GetFile("file") ?? throw AppError.Validation("No file was sent.");
            if (file.Length > TableFileParser.MaxBytes) throw AppError.Validation("The file is bigger than 10 MB.");
            using var ms = new MemoryStream();
            await file.CopyToAsync(ms, ct);
            var t = TableFileParser.Parse(file.FileName, ms.ToArray());
            return Results.Ok(new { rows = t.Rows, truncated = t.Truncated, kind = t.Kind });
        }).RequireAuthorization().RequireRateLimiting("optimize").DisableAntiforgery();
    }
}
