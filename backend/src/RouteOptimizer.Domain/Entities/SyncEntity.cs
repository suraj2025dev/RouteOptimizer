namespace RouteOptimizer.Domain.Entities;

/// <summary>
/// A row that is copied to the driver's phones. Every change gets a new <see cref="Version"/> from one
/// server-wide sequence, so a phone asks "everything after version N" to catch up. Deletions are kept as
/// tombstones (<see cref="Deleted"/>) so other phones learn about them.
/// </summary>
public abstract class SyncEntity
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public long Version { get; set; }
    public bool Deleted { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset UpdatedAt { get; set; }
}
