namespace RouteOptimizer.Infrastructure.Persistence;

using System.Data;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Domain.Entities;

public sealed class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options), IAppDb
{
    public DbSet<User> Users => Set<User>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
    public DbSet<EmailToken> EmailTokens => Set<EmailToken>();
    public DbSet<StopType> StopTypes => Set<StopType>();
    public DbSet<Route> Routes => Set<Route>();
    public DbSet<Stop> Stops => Set<Stop>();
    public DbSet<ImportTemplate> ImportTemplates => Set<ImportTemplate>();
    public DbSet<VoiceClip> VoiceClips => Set<VoiceClip>();
    public DbSet<PodFile> PodFiles => Set<PodFile>();
    public DbSet<Transfer> Transfers => Set<Transfer>();
    public DbSet<CrashReport> CrashReports => Set<CrashReport>();
    public DbSet<Subscription> Subscriptions => Set<Subscription>();
    public DbSet<AppliedMutation> AppliedMutations => Set<AppliedMutation>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<User>().ToTable("users");
        b.Entity<RefreshToken>().ToTable("refresh_tokens");
        b.Entity<EmailToken>().ToTable("email_tokens");
        b.Entity<StopType>().ToTable("stop_types");
        b.Entity<Route>(e =>
        {
            e.ToTable("routes");
            e.Property(r => r.Breaks).HasColumnType("jsonb");
            e.Property(r => r.Zones).HasColumnType("jsonb");
        });
        b.Entity<ImportTemplate>(e =>
        {
            e.ToTable("import_templates");
            e.Property(t => t.Mapping).HasColumnType("jsonb");
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
        });
        b.Entity<VoiceClip>(e =>
        {
            e.ToTable("voice_clips");
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
            e.HasOne<Route>().WithMany().HasForeignKey(x => x.RouteId);
        });
        b.Entity<PodFile>(e =>
        {
            e.ToTable("pod_files");
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
            e.HasOne<Stop>().WithMany().HasForeignKey(x => x.StopId);
        });
        b.Entity<Transfer>(e =>
        {
            e.ToTable("transfers");
            e.Property(t => t.Payload).HasColumnType("jsonb");
            e.HasOne<User>().WithMany().HasForeignKey(x => x.FromUserId);
        });
        b.Entity<Subscription>(e =>
        {
            e.ToTable("subscriptions");
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
        });
        b.Entity<AppliedMutation>().ToTable("applied_mutations");
        b.Entity<CrashReport>(e =>
        {
            e.ToTable("crash_reports");
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.SetNull);
        });
        b.Entity<Stop>(e =>
        {
            e.ToTable("stops");
            e.ComplexProperty(s => s.Address, a => a.ToJson("address"));
            e.Property(s => s.TimeWindows).HasColumnName("time_windows");
            e.HasOne<Route>().WithMany().HasForeignKey(s => s.RouteId);
            e.HasOne<StopType>().WithMany().HasForeignKey(s => s.StopTypeId);
        });

        // Declared so EF inserts parents before children in one save (the database has the same foreign keys).
        b.Entity<RefreshToken>().HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
        b.Entity<EmailToken>().HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
        b.Entity<StopType>().HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
        b.Entity<Route>().HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
        b.Entity<Stop>().HasOne<User>().WithMany().HasForeignKey(x => x.UserId);
        b.Entity<AppliedMutation>().HasOne<User>().WithMany().HasForeignKey(x => x.UserId);

        foreach (var entity in b.Model.GetEntityTypes())
            foreach (var p in entity.GetProperties())
                if (p.GetColumnName() == p.Name) p.SetColumnName(Snake(p.Name));
    }

    public void DiscardPendingChanges()
    {
        foreach (var entry in ChangeTracker.Entries().ToList())
        {
            switch (entry.State)
            {
                case EntityState.Added: entry.State = EntityState.Detached; break;
                case EntityState.Modified or EntityState.Deleted:
                    entry.CurrentValues.SetValues(entry.OriginalValues);
                    entry.State = EntityState.Unchanged;
                    break;
            }
        }
    }

    public async Task<T> InUsersWriteAsync<T>(Guid[] userIds, Func<Task<T>> work, CancellationToken ct = default)
    {
        if (Database.CurrentTransaction is not null) throw new InvalidOperationException("Nested user write.");
        var strategy = Database.CreateExecutionStrategy();
        return await strategy.ExecuteAsync(async () =>
        {
            await using var tx = await Database.BeginTransactionAsync(ct);
            // Transaction-scoped lock on each user: released by commit/rollback. Always in the same order, so two
            // drivers handing stops to each other at the same moment cannot block each other for good.
            foreach (var id in userIds.Distinct().Order())
                await Database.ExecuteSqlRawAsync("SELECT pg_advisory_xact_lock(hashtextextended({0}, 0))", [id.ToString()], ct);
            var result = await work();
            await SaveChangesAsync(ct);
            await tx.CommitAsync(ct);
            return result;
        });
    }

    public async Task<T> InSnapshotAsync<T>(Func<Task<T>> work, CancellationToken ct = default)
    {
        var strategy = Database.CreateExecutionStrategy();
        return await strategy.ExecuteAsync(async () =>
        {
            await using var tx = await Database.BeginTransactionAsync(IsolationLevel.RepeatableRead, ct);
            var result = await work();
            await tx.CommitAsync(ct);
            return result;
        });
    }

    async Task<int> IAppDb.SaveChangesAsync(CancellationToken ct) => await SaveChangesAsync(ct);

    public override async Task<int> SaveChangesAsync(CancellationToken ct = default)
    {
        // Every new or changed synced row gets a fresh version from the shared sequence.
        var changed = ChangeTracker.Entries<SyncEntity>()
            .Where(e => e.State is EntityState.Added or EntityState.Modified).ToList();
        if (changed.Count > 0)
        {
            var versions = await Database
                .SqlQueryRaw<long>("SELECT nextval('sync_version') AS \"Value\" FROM generate_series(1, {0})", changed.Count)
                .ToListAsync(ct);
            versions.Sort();
            for (var i = 0; i < changed.Count; i++) changed[i].Entity.Version = versions[i];
        }
        return await base.SaveChangesAsync(ct);
    }

    internal static string Snake(string name)
    {
        var sb = new StringBuilder();
        for (var i = 0; i < name.Length; i++)
        {
            var c = name[i];
            if (char.IsUpper(c) && i > 0) sb.Append('_');
            sb.Append(char.ToLowerInvariant(c));
        }
        return sb.ToString();
    }
}
