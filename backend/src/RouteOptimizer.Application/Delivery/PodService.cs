namespace RouteOptimizer.Application.Delivery;

using Microsoft.EntityFrameworkCore;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Domain.Entities;

public interface IPodStorage
{
    Task<string> SaveAsync(Guid userId, Guid id, string extension, Stream data, CancellationToken ct);
    Stream? OpenRead(string relativePath);
    void DeleteUserFiles(Guid userId);
}

/// <summary>Stores proof-of-delivery photos and signatures. The stop row (synced) lists their ids.</summary>
public sealed class PodService(IAppDb db, IPodStorage storage, IClock clock)
{
    public const long MaxBytes = 3 * 1024 * 1024;
    public const int MaxFilesPerStop = 12;
    private static readonly Dictionary<string, string> Types = new(StringComparer.OrdinalIgnoreCase)
    {
        [".jpg"] = "image/jpeg", [".jpeg"] = "image/jpeg", [".png"] = "image/png", [".webp"] = "image/webp",
    };

    /// <summary>Idempotent: the same file id uploaded again is accepted without replacing the first copy.</summary>
    public async Task UploadAsync(Guid userId, Guid fileId, Guid stopId, string kind, string fileName, long length, Stream data, CancellationToken ct)
    {
        if (kind is not ("photo" or "signature")) throw AppError.Validation("kind must be photo or signature.");
        var ext = Path.GetExtension(fileName);
        if (!Types.TryGetValue(ext, out var type)) throw AppError.Validation("Send a .jpg, .png or .webp image.");
        if (length <= 0 || length > MaxBytes) throw AppError.Validation("Images can be at most 3 MB.");

        var existing = await db.PodFiles.FirstOrDefaultAsync(f => f.Id == fileId, ct);
        if (existing is not null)
        {
            if (existing.UserId != userId) throw AppError.NotFound("Stop not found.");
            return;
        }
        var stop = await db.Stops.FirstOrDefaultAsync(s => s.Id == stopId, ct);
        if (stop is null || stop.UserId != userId || stop.Deleted) throw AppError.NotFound("Stop not found.");
        if (await db.PodFiles.CountAsync(f => f.StopId == stopId, ct) >= MaxFilesPerStop) throw AppError.Validation("Too many files for one stop.");

        var path = await storage.SaveAsync(userId, fileId, ext.ToLowerInvariant(), data, ct);
        db.PodFiles.Add(new PodFile { Id = fileId, UserId = userId, StopId = stopId, Kind = kind, Path = path, ContentType = type, Bytes = (int)length, CreatedAt = clock.Now });
        try { await db.SaveChangesAsync(ct); }
        catch (DbUpdateException)
        {
            // A parallel retry of the same upload may have saved it first; anything else is a real failure.
            db.DiscardPendingChanges();
            if (!await db.PodFiles.AsNoTracking().AnyAsync(f => f.Id == fileId && f.UserId == userId, ct)) throw;
        }
    }

    public async Task<(Stream Data, string ContentType)> OpenAsync(Guid userId, Guid fileId, CancellationToken ct)
    {
        var f = await db.PodFiles.AsNoTracking().FirstOrDefaultAsync(x => x.Id == fileId, ct);
        if (f is null || f.UserId != userId) throw AppError.NotFound("File not found.");
        var s = storage.OpenRead(f.Path) ?? throw AppError.NotFound("File not found.");
        return (s, f.ContentType);
    }
}
