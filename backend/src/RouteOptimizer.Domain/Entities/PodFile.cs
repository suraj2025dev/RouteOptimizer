namespace RouteOptimizer.Domain.Entities;

/// <summary>A proof-of-delivery photo or signature. Server-only: phones refer to it by id from the stop.</summary>
public class PodFile
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public Guid StopId { get; set; }
    /// <summary>photo or signature.</summary>
    public string Kind { get; set; } = "photo";
    public string Path { get; set; } = "";
    public string ContentType { get; set; } = "image/jpeg";
    public int Bytes { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
}
