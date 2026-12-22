namespace RouteOptimizer.Application.Diagnostics;

using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Domain.Entities;

public sealed record CrashReportRequest(string? AppVersion, string? Platform, string? Message, string? Stack, bool Fatal, DateTimeOffset? OccurredAt);

public sealed class AlertOptions
{
    /// <summary>Where crash and downtime alerts go. Empty: no alert e-mails.</summary>
    public string Email { get; set; } = "";
}

/// <summary>
/// Stores crash reports and e-mails the operator the first time an error is seen in a day.
/// Reports hold the error and stack trace only; the app strips nothing else in, so no addresses or customer data.
/// </summary>
public sealed class CrashService(IAppDb db, IEmailSender email, IClock clock, Microsoft.Extensions.Options.IOptions<AlertOptions> alerts, ILogger<CrashService> log)
{
    public const int MaxMessage = 2_000, MaxStack = 16_000;
    public static readonly TimeSpan Keep = TimeSpan.FromDays(90);

    public async Task RecordAsync(Guid? userId, CrashReportRequest req, CancellationToken ct)
    {
        var message = Clip(req.Message, MaxMessage);
        if (message.Length == 0) throw AppError.Validation("Message is required.");
        var stack = Clip(req.Stack, MaxStack);
        var now = clock.Now;
        var fp = Fingerprint(message, stack);

        var seenToday = await db.CrashReports.AnyAsync(c => c.Fingerprint == fp && c.ReceivedAt > now.AddDays(-1), ct);
        db.CrashReports.Add(new CrashReport
        {
            Id = Guid.CreateVersion7(), UserId = userId, Fingerprint = fp,
            AppVersion = Clip(req.AppVersion, 40), Platform = Clip(req.Platform, 80),
            Message = message, Stack = stack, Fatal = req.Fatal,
            OccurredAt = req.OccurredAt is { } t && t <= now && t > now.AddDays(-30) ? t : now, ReceivedAt = now,
        });
        await db.SaveChangesAsync(ct);
        await db.CrashReports.Where(c => c.ReceivedAt < now - Keep).ExecuteDeleteAsync(ct);

        var to = alerts.Value.Email;
        if (!seenToday && !string.IsNullOrWhiteSpace(to))
        {
            try
            {
                await email.SendAsync(to, $"Route Optimizer: new app error ({Clip(req.AppVersion, 40)})",
                    $"A new error was reported by the app.\n\nVersion: {req.AppVersion}\nPhone: {req.Platform}\nFatal: {req.Fatal}\n\n{message}\n\n{Clip(stack, 3000)}\n\nFingerprint {fp}. Further reports of this error today are stored without another e-mail.", ct);
            }
            catch (Exception e)
            {
                log.LogWarning(e, "Could not send the crash alert e-mail");
            }
        }
    }

    public static string Fingerprint(string message, string stack)
    {
        var top = string.Join('\n', stack.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).Take(5));
        // Numbers in messages (ids, counts, positions) would split one bug into many fingerprints.
        var first = System.Text.RegularExpressions.Regex.Replace(message.Split('\n')[0], @"\d+", "#");
        return Secrets.Sha256(first + "\n" + top)[..16];
    }

    private static string Clip(string? s, int max)
    {
        var t = (s ?? "").Trim();
        return t.Length > max ? t[..max] : t;
    }
}
