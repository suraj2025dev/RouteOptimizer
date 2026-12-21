namespace RouteOptimizer.Domain.Entities;

/// <summary>
/// A dictated recording of one or more addresses. The audio is kept on the server (and on the phone that made it)
/// so the driver can play it back to check a stop; the transcript is turned into stops on the phone.
/// </summary>
public class VoiceClip : SyncEntity
{
    public Guid RouteId { get; set; }
    public int DurationMs { get; set; }
    /// <summary>pending (no audio yet), uploaded (audio kept, no text yet), done, failed.</summary>
    public string Status { get; set; } = VoiceStatuses.Pending;
    public string Transcript { get; set; } = "";
    public bool StopsCreated { get; set; }
    /// <summary>Server-only: where the audio file is stored, relative to the voice storage folder. Not sent to phones.</summary>
    public string? AudioPath { get; set; }
    public string? AudioContentType { get; set; }
}

public static class VoiceStatuses
{
    public const string Pending = "pending";
    public const string Uploaded = "uploaded";
    public const string Done = "done";
    public const string Failed = "failed";
    public static readonly string[] All = [Pending, Uploaded, Done, Failed];
}
