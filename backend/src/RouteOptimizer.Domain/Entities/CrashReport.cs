namespace RouteOptimizer.Domain.Entities;

/// <summary>An app crash or unhandled error sent by a phone. Kept 90 days on our own server.</summary>
public class CrashReport
{
    public Guid Id { get; set; }
    public Guid? UserId { get; set; }
    /// <summary>Same error from the same place: hash of the message's first line and the top of the stack.</summary>
    public string Fingerprint { get; set; } = "";
    public string AppVersion { get; set; } = "";
    public string Platform { get; set; } = "";
    public string Message { get; set; } = "";
    public string Stack { get; set; } = "";
    public bool Fatal { get; set; }
    public DateTimeOffset OccurredAt { get; set; }
    public DateTimeOffset ReceivedAt { get; set; }
}
