namespace RouteOptimizer.Application.Common;

using Microsoft.EntityFrameworkCore;
using RouteOptimizer.Domain.Entities;

public interface IAppDb
{
    DbSet<User> Users { get; }
    DbSet<RefreshToken> RefreshTokens { get; }
    DbSet<EmailToken> EmailTokens { get; }
    DbSet<StopType> StopTypes { get; }
    DbSet<Route> Routes { get; }
    DbSet<Stop> Stops { get; }
    DbSet<ImportTemplate> ImportTemplates { get; }
    DbSet<VoiceClip> VoiceClips { get; }
    DbSet<PodFile> PodFiles { get; }
    DbSet<Transfer> Transfers { get; }
    DbSet<Subscription> Subscriptions { get; }
    DbSet<CrashReport> CrashReports { get; }
    DbSet<AppliedMutation> AppliedMutations { get; }

    Task<int> SaveChangesAsync(CancellationToken ct = default);

    /// <summary>Forgets every unsaved change (new rows are dropped, edited rows go back to their saved values).</summary>
    void DiscardPendingChanges();

    /// <summary>
    /// Runs <paramref name="work"/> in a transaction holding the user's write lock, then saves and commits.
    /// Every change to a user's synced rows goes through here, so their versions are committed in order and a
    /// phone that pulls "after version N" can never miss a row committed late with a smaller version.
    /// </summary>
    Task<T> InUserWriteAsync<T>(Guid userId, Func<Task<T>> work, CancellationToken ct = default) => InUsersWriteAsync([userId], work, ct);

    /// <summary>The same for a change to several users' rows: all of it is saved, or none.</summary>
    Task<T> InUsersWriteAsync<T>(Guid[] userIds, Func<Task<T>> work, CancellationToken ct = default);

    /// <summary>Runs <paramref name="work"/> so that all its queries see the database as it was at the first one.</summary>
    Task<T> InSnapshotAsync<T>(Func<Task<T>> work, CancellationToken ct = default);
}

public interface IClock
{
    DateTimeOffset Now { get; }
}

public interface IPasswordHasher
{
    string Hash(string password);
    bool Verify(string password, string hash);
}

public interface IAccessTokenIssuer
{
    /// <summary>Returns a signed short-lived JWT for the user and its lifetime in seconds.</summary>
    (string Token, int ExpiresInSeconds) Issue(User user);
}

public interface IEmailSender
{
    Task SendAsync(string to, string subject, string body, CancellationToken ct = default);
}

/// <summary>Domain row recording a processed sync mutation so a retried upload is not applied twice.</summary>
public class AppliedMutation
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string Status { get; set; } = "";
    public string? Error { get; set; }
    public long? Version { get; set; }
    public DateTimeOffset AppliedAt { get; set; }
}
