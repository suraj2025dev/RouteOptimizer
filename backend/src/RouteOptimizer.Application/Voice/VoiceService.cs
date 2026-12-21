namespace RouteOptimizer.Application.Voice;

using Microsoft.Extensions.Logging;
using RouteOptimizer.Application.Auth;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Sync;
using RouteOptimizer.Domain.Entities;

/// <summary>Turns speech into text. The server talks to a self-hosted Whisper with an OpenAI-style API.</summary>
public interface ITranscriber
{
    /// <summary>False when no transcription server is set up: audio is still kept for playback.</summary>
    bool Enabled { get; }
    Task<string> TranscribeAsync(Stream audio, string fileName, string? language, string? prompt, CancellationToken ct);
}

/// <summary>Where recordings are kept. Paths are relative and never come from the client.</summary>
public interface IVoiceStorage
{
    Task<string> SaveAsync(Guid userId, Guid clipId, string extension, Stream audio, CancellationToken ct);
    Stream? OpenRead(string relativePath);
    void DeleteUserFiles(Guid userId);
}

public sealed record VoiceUploadResult(Guid Id, string Status, string Transcript, string? Message = null);

public sealed class VoiceService(IAppDb db, SyncService sync, AuthService auth, ITranscriber transcriber, IVoiceStorage storage, IClock clock, ILogger<VoiceService> log)
{
    public static readonly Dictionary<string, string> AllowedTypes = new(StringComparer.OrdinalIgnoreCase)
    {
        [".m4a"] = "audio/mp4", [".aac"] = "audio/aac", [".mp4"] = "audio/mp4", [".wav"] = "audio/wav",
        [".ogg"] = "audio/ogg", [".opus"] = "audio/ogg", [".webm"] = "audio/webm", [".mp3"] = "audio/mpeg",
    };

    /// <summary>
    /// Keeps the audio and transcribes it. Safe to call again with the same clip id: a stored recording is not
    /// replaced, and transcription is retried only if it has not succeeded yet.
    /// </summary>
    public async Task<VoiceUploadResult> UploadAsync(Guid userId, Guid clipId, Guid routeId, int durationMs, string fileName, Stream audio, CancellationToken ct)
    {
        var ext = Path.GetExtension(fileName);
        if (!AllowedTypes.TryGetValue(ext, out var contentType)) throw AppError.Validation("Send the recording as .m4a, .aac, .wav, .ogg, .webm or .mp3.");
        if (durationMs < 0 || durationMs > VoiceLimits.MaxDurationMs) throw AppError.Validation("Recordings can be at most 10 minutes long.");

        var clip = await db.InUserWriteAsync(userId, async () =>
        {
            try
            {
                var row = await sync.FindVoiceClipAsync(userId, clipId, ct);
                if (row is { Deleted: true }) throw AppError.Conflict("deleted", "This recording was deleted.");
                row ??= await sync.NewVoiceClipAsync(userId, clipId, routeId, clock.Now, ct);
                if (row.RouteId != routeId) throw AppError.Validation("This recording belongs to another route.");
                if (row.AudioPath is null)
                {
                    row.AudioPath = await storage.SaveAsync(userId, clipId, ext.ToLowerInvariant(), audio, ct);
                    row.AudioContentType = contentType;
                    row.DurationMs = durationMs;
                    row.Status = VoiceStatuses.Uploaded;
                    row.UpdatedAt = clock.Now;
                }
                return row;
            }
            catch (FieldError fe) { throw new AppError(fe.Code, fe.Message); }
        }, ct);

        if (clip.Status == VoiceStatuses.Done) return new(clip.Id, clip.Status, clip.Transcript);
        if (!transcriber.Enabled)
            return new(clip.Id, clip.Status, "", "Voice-to-text is not set up on the server yet. The recording is saved for playback.");

        string text;
        try
        {
            var profile = await auth.GetProfileAsync(userId, ct);
            var (language, prompt) = Hints(profile.CountryCode);
            await using var stored = storage.OpenRead(clip.AudioPath!) ?? throw new IOException("Stored recording is missing.");
            text = (await transcriber.TranscribeAsync(stored, $"{clip.Id}{ext}", language, prompt, ct)).Trim();
        }
        catch (Exception e) when (e is HttpRequestException or TaskCanceledException or IOException && !ct.IsCancellationRequested)
        {
            log.LogWarning("Transcription failed for a recording: {Error}", e.Message);
            return new(clip.Id, clip.Status, "", "Voice-to-text is busy or unreachable. The recording is saved; try again later.");
        }

        return await db.InUserWriteAsync(userId, async () =>
        {
            var row = (await sync.FindVoiceClipAsync(userId, clipId, ct))!;
            if (row.Status != VoiceStatuses.Done)
            {
                // A transcript the driver already typed by hand is kept.
                if (row.Transcript.Length == 0) row.Transcript = text.Length > VoiceLimits.MaxTranscript ? text[..VoiceLimits.MaxTranscript] : text;
                row.Status = VoiceStatuses.Done;
                row.UpdatedAt = clock.Now;
            }
            return new VoiceUploadResult(row.Id, row.Status, row.Transcript);
        }, ct);
    }

    public async Task<(Stream Audio, string ContentType)> OpenAudioAsync(Guid userId, Guid clipId, CancellationToken ct)
    {
        VoiceClip? clip;
        try { clip = await sync.FindVoiceClipAsync(userId, clipId, ct); }
        catch (FieldError) { clip = null; }
        if (clip is null || clip.Deleted || clip.AudioPath is null) throw AppError.NotFound("Recording not found.");
        var s = storage.OpenRead(clip.AudioPath) ?? throw AppError.NotFound("Recording not found.");
        return (s, clip.AudioContentType ?? "application/octet-stream");
    }

    /// <summary>Language and vocabulary hints. Nepal: Nepali or English, so the language is left to detection.</summary>
    internal static (string? Language, string Prompt) Hints(string countryCode) => countryCode switch
    {
        "AU" => ("en", "Delivery addresses in Australia, e.g. 12 King Street, Newtown NSW 2042. Next stop."),
        _ => (null, "Delivery addresses in Nepal, e.g. Thamel Marg, Ward 26, Kathmandu; Lakeside, Pokhara. Next stop."),
    };
}
