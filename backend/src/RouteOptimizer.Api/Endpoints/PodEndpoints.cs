namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Delivery;

public static class PodEndpoints
{
    public static void MapPod(this IEndpointRouteBuilder app)
    {
        var g = app.MapGroup("/v1/pod").RequireAuthorization();

        // multipart: file, stopId, kind (photo | signature). The file id is chosen by the phone, so retries are safe.
        g.MapPost("/{id:guid}", async (Guid id, HttpRequest req, HttpContext http, PodService pod, CancellationToken ct) =>
        {
            if (!req.HasFormContentType) throw AppError.Validation("Send the image as multipart/form-data.");
            var form = await req.ReadFormAsync(ct);
            var file = form.Files.GetFile("file") ?? throw AppError.Validation("No image was sent.");
            if (!Guid.TryParse(form["stopId"], out var stopId)) throw AppError.Validation("stopId is required.");
            await using var s = file.OpenReadStream();
            await pod.UploadAsync(http.User.UserId(), id, stopId, form["kind"].ToString(), file.FileName, file.Length, s, ct);
            return Results.NoContent();
        }).DisableAntiforgery();

        g.MapGet("/{id:guid}", async (Guid id, HttpContext http, PodService pod, CancellationToken ct) =>
        {
            var (data, type) = await pod.OpenAsync(http.User.UserId(), id, ct);
            return Results.Stream(data, type);
        });
    }
}
