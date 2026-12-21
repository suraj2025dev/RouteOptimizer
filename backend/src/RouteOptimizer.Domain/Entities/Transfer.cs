namespace RouteOptimizer.Domain.Entities;

/// <summary>Stops offered by one driver to another through a short code (QR or link). Usable once, for 48 hours.</summary>
public class Transfer
{
    public Guid Id { get; set; }
    public string Code { get; set; } = "";
    public Guid FromUserId { get; set; }
    public List<Guid> StopIds { get; set; } = [];
    /// <summary>JSON array of stop copies (address, position, recipient, notes, package details, windows).</summary>
    public string Payload { get; set; } = "[]";
    public string Note { get; set; } = "";
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset ExpiresAt { get; set; }
    public Guid? AcceptedBy { get; set; }
    public DateTimeOffset? AcceptedAt { get; set; }
    public Guid? AcceptedRouteId { get; set; }
}
