namespace RouteOptimizer.Application.Auth;

using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Delivery;
using RouteOptimizer.Application.Voice;

public sealed record DeleteAccountRequest(string Password);

/// <summary>
/// Deletes an account and everything in it: routes, stops, templates, voice clips, delivery proof, sign-ins and the
/// subscription record (the database cascades from the user row), then the user's files on disk.
/// A Google Play subscription is not cancelled by this; the app tells the user to cancel it in Play first.
/// </summary>
public sealed class AccountService(IAppDb db, IPasswordHasher hasher, IVoiceStorage voice, IPodStorage pod, ILogger<AccountService> log)
{
    public async Task DeleteAsync(Guid userId, string? password, CancellationToken ct)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == userId, ct)
            ?? throw AppError.Unauthorized("invalid_token", "Please sign in again.");
        await DeleteVerifiedAsync(user.Id, user.PasswordHash, password, ct);
    }

    /// <summary>For the web form: e-mail and password instead of a signed-in phone.</summary>
    public async Task DeleteByCredentialsAsync(string? email, string? password, CancellationToken ct)
    {
        var addr = (email ?? "").Trim().ToLowerInvariant();
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == addr, ct);
        if (user is null)
        {
            hasher.Verify(password ?? "", AuthService.DummyHash); // same timing as a real account
            throw AppError.Unauthorized("invalid_credentials", "E-mail or password is wrong.");
        }
        await DeleteVerifiedAsync(user.Id, user.PasswordHash, password, ct);
    }

    private async Task DeleteVerifiedAsync(Guid userId, string passwordHash, string? password, CancellationToken ct)
    {
        if (!hasher.Verify(password ?? "", passwordHash))
            throw AppError.Unauthorized("invalid_credentials", "The password is wrong.");

        await db.InUserWriteAsync(userId, async () => await db.Users.Where(u => u.Id == userId).ExecuteDeleteAsync(ct), ct);

        try
        {
            voice.DeleteUserFiles(userId);
            pod.DeleteUserFiles(userId);
        }
        catch (Exception e)
        {
            // The account is already gone; leftover files are unreachable. Log the id only.
            log.LogWarning(e, "Could not remove files of deleted account {UserId}", userId);
        }
        log.LogInformation("Account {UserId} deleted", userId);
    }
}
