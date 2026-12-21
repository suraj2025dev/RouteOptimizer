namespace RouteOptimizer.Api.Endpoints;

using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Sync;
using RouteOptimizer.Application.Voice;

public static class VoiceEndpoints
{
    public static void MapVoice(this IEndpointRouteBuilder app)
    {
        var g = app.MapGroup("/v1/voice").RequireAuthorization();

        // multipart: file (audio), routeId, durationMs. Repeatable: retries transcription if it did not finish.
        g.MapPost("/{id:guid}/audio", async (Guid id, HttpRequest req, HttpContext http, VoiceService voice, CancellationToken ct) =>
        {
            if (!req.HasFormContentType) throw AppError.Validation("Send the recording as multipart/form-data.");
            var form = await req.ReadFormAsync(ct);
            var file = form.Files.GetFile("file") ?? throw AppError.Validation("No recording was sent.");
            if (file.Length == 0 || file.Length > VoiceLimits.MaxBytes) throw AppError.Validation("Recordings can be at most 15 MB.");
            if (!Guid.TryParse(form["routeId"], out var routeId)) throw AppError.Validation("routeId is required.");
            _ = int.TryParse(form["durationMs"], out var durationMs);
            await using var s = file.OpenReadStream();
            return Results.Ok(await voice.UploadAsync(http.User.UserId(), id, routeId, durationMs, file.FileName, s, ct));
        }).RequireRateLimiting("optimize").DisableAntiforgery()
          .WithMetadata(new Microsoft.AspNetCore.Mvc.RequestSizeLimitAttribute(VoiceLimits.MaxBytes + 64 * 1024));

        g.MapGet("/{id:guid}/audio", async (Guid id, HttpContext http, VoiceService voice, CancellationToken ct) =>
        {
            var (audio, type) = await voice.OpenAudioAsync(http.User.UserId(), id, ct);
            return Results.Stream(audio, type, enableRangeProcessing: true);
        });
    }
}
