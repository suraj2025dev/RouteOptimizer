namespace RouteOptimizer.Application.Auth;

using System.Net.Mail;
using Microsoft.EntityFrameworkCore;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Domain.Entities;

public sealed record AuthResult(string AccessToken, int ExpiresIn, string RefreshToken, ProfileDto Profile);

public sealed record ProfileDto(Guid Id, string Email, string DisplayName, string CountryCode, string ThemeMode, bool EmailConfirmed);

public sealed record RegisterRequest(string Email, string Password, string? DisplayName, string? CountryCode, string? DeviceName);
public sealed record LoginRequest(string Email, string Password, string? DeviceName);
public sealed record RefreshRequest(string RefreshToken);
public sealed record ConfirmEmailRequest(string Code);
public sealed record ForgotPasswordRequest(string Email);
public sealed record ResetPasswordRequest(string Email, string Code, string NewPassword);
public sealed record UpdateProfileRequest(string? DisplayName, string? CountryCode, string? ThemeMode);

public static class SupportedCountries
{
    public static readonly string[] All = ["NP", "AU"];
    public static bool IsSupported(string? code) => code is not null && All.Contains(code.ToUpperInvariant());
}

public sealed class AuthService(IAppDb db, IPasswordHasher hasher, IAccessTokenIssuer tokens, IEmailSender email, IClock clock, Billing.PlanService plans)
{
    public static readonly TimeSpan RefreshLifetime = TimeSpan.FromDays(60);
    public static readonly TimeSpan CodeLifetime = TimeSpan.FromMinutes(30);
    public const int MinPasswordLength = 8;

    public async Task<AuthResult> RegisterAsync(RegisterRequest req, CancellationToken ct)
    {
        var emailAddr = NormalizeEmail(req.Email);
        ValidatePassword(req.Password);
        var country = (req.CountryCode ?? "NP").ToUpperInvariant();
        if (!SupportedCountries.IsSupported(country)) throw AppError.Validation("Country must be NP or AU.");
        if (await db.Users.AnyAsync(u => u.Email == emailAddr, ct))
            throw AppError.Conflict("email_taken", "An account with this e-mail already exists.");

        var now = clock.Now;
        var user = new User
        {
            Id = Guid.CreateVersion7(), Email = emailAddr, PasswordHash = hasher.Hash(req.Password),
            DisplayName = (req.DisplayName ?? "").Trim(), CountryCode = country, CreatedAt = now, UpdatedAt = now,
        };
        if (user.DisplayName.Length > 80) throw AppError.Validation("Name is too long.");

        var code = Secrets.NewCode();
        await db.InUserWriteAsync(user.Id, () =>
        {
            db.Users.Add(user);
            foreach (var st in BuiltInStopTypes(user.Id, now)) db.StopTypes.Add(st);
            db.EmailTokens.Add(NewEmailToken(user.Id, EmailTokenPurposes.Confirm, code, now));
            return Task.FromResult(0);
        }, ct);

        try
        {
            await email.SendAsync(user.Email, "Confirm your e-mail", $"Your confirmation code is {code}. It expires in 30 minutes.", ct);
        }
        catch (AppError)
        {
            // The account exists by now, so failing here would leave the driver with "already exists" on the next try.
            // They are signed in and can ask for a new code in Settings.
        }
        return await IssueAsync(user, req.DeviceName, Guid.CreateVersion7(), ct);
    }

    public async Task<AuthResult> LoginAsync(LoginRequest req, CancellationToken ct)
    {
        var emailAddr = (req.Email ?? "").Trim().ToLowerInvariant();
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == emailAddr, ct);
        // Verify against a dummy hash when the user is unknown so timing does not reveal which e-mails exist.
        var ok = hasher.Verify(req.Password ?? "", user?.PasswordHash ?? DummyHash);
        if (user is null || !ok) throw AppError.Unauthorized("invalid_credentials", "E-mail or password is wrong.");
        return await IssueAsync(user, req.DeviceName, Guid.CreateVersion7(), ct);
    }

    /// <summary>
    /// Exchanges a refresh token for a new pair (rotation). Presenting a token that was already exchanged normally
    /// means it leaked, so every token of that sign-in is revoked. The exception is a phone that lost signal before the
    /// answer arrived: it still holds the old token, and nobody has used the new one. It gets another pair and the lost
    /// one is retired. There is no time limit, because the signal can be gone for hours. A thief who does this first is
    /// still caught: the phone then presents the retired token, and that revokes everything.
    /// </summary>
    public async Task<AuthResult> RefreshAsync(RefreshRequest req, CancellationToken ct)
    {
        var hash = Secrets.Sha256(req.RefreshToken ?? "");
        var token = await db.RefreshTokens.FirstOrDefaultAsync(t => t.TokenHash == hash, ct)
            ?? throw AppError.Unauthorized("invalid_refresh", "Please sign in again.");
        var now = clock.Now;

        var lost = token.RevokedAt is null && token.ReplacedById is Guid next
            ? await db.RefreshTokens.FirstOrDefaultAsync(t => t.Id == next && t.RevokedAt == null && t.ReplacedById == null, ct)
            : null;
        if (lost is null && (token.ReplacedById is not null || token.RevokedAt is not null))
        {
            if (token.ReplacedById is not null)
            {
                await db.RefreshTokens.Where(t => t.FamilyId == token.FamilyId && t.RevokedAt == null)
                    .ExecuteUpdateAsync(s => s.SetProperty(t => t.RevokedAt, now), ct);
            }
            throw AppError.Unauthorized("invalid_refresh", "Please sign in again.");
        }
        if (token.ExpiresAt <= now) throw AppError.Unauthorized("invalid_refresh", "Please sign in again.");

        var user = await db.Users.FirstAsync(u => u.Id == token.UserId, ct);
        var result = await IssueAsync(user, token.DeviceName, token.FamilyId, ct, replacing: token, lost: lost);
        return result;
    }

    public async Task LogoutAsync(RefreshRequest req, CancellationToken ct)
    {
        var hash = Secrets.Sha256(req.RefreshToken ?? "");
        var token = await db.RefreshTokens.FirstOrDefaultAsync(t => t.TokenHash == hash, ct);
        if (token is null) return;
        await db.RefreshTokens.Where(t => t.FamilyId == token.FamilyId && t.RevokedAt == null)
            .ExecuteUpdateAsync(s => s.SetProperty(t => t.RevokedAt, clock.Now), ct);
    }

    public async Task<ProfileDto> GetProfileAsync(Guid userId, CancellationToken ct) =>
        ToProfile(await db.Users.FirstOrDefaultAsync(u => u.Id == userId, ct)
            ?? throw AppError.Unauthorized("invalid_token", "Please sign in again."));

    public async Task<ProfileDto> UpdateProfileAsync(Guid userId, UpdateProfileRequest req, CancellationToken ct)
    {
        var user = await db.Users.FirstAsync(u => u.Id == userId, ct);
        if (req.DisplayName is not null)
        {
            var n = req.DisplayName.Trim();
            if (n.Length > 80) throw AppError.Validation("Name is too long.");
            user.DisplayName = n;
        }
        if (req.CountryCode is not null)
        {
            if (!SupportedCountries.IsSupported(req.CountryCode)) throw AppError.Validation("Country must be NP or AU.");
            user.CountryCode = req.CountryCode.ToUpperInvariant();
        }
        if (req.ThemeMode is not null)
        {
            if (!ThemeModes.All.Contains(req.ThemeMode)) throw AppError.Validation("Theme must be auto, light or dark.");
            user.ThemeMode = req.ThemeMode;
        }
        user.UpdatedAt = clock.Now;
        await db.SaveChangesAsync(ct);
        return ToProfile(user);
    }

    public async Task ResendConfirmationAsync(Guid userId, CancellationToken ct)
    {
        var user = await db.Users.FirstAsync(u => u.Id == userId, ct);
        if (user.EmailConfirmedAt is not null) return;
        var since = clock.Now.AddMinutes(-1);
        if (await db.EmailTokens.AnyAsync(t => t.UserId == userId && t.Purpose == EmailTokenPurposes.Confirm && t.CreatedAt > since, ct))
            throw new AppError("too_soon", "A code was sent less than a minute ago.", 429);
        var code = Secrets.NewCode();
        db.EmailTokens.Add(NewEmailToken(userId, EmailTokenPurposes.Confirm, code, clock.Now));
        await db.SaveChangesAsync(ct);
        await email.SendAsync(user.Email, "Confirm your e-mail", $"Your confirmation code is {code}. It expires in 30 minutes.", ct);
    }

    public async Task<ProfileDto> ConfirmEmailAsync(Guid userId, ConfirmEmailRequest req, CancellationToken ct)
    {
        var user = await db.Users.FirstAsync(u => u.Id == userId, ct);
        if (user.EmailConfirmedAt is null)
        {
            await UseCodeAsync(userId, EmailTokenPurposes.Confirm, req.Code, ct);
            user.EmailConfirmedAt = clock.Now;
            await db.SaveChangesAsync(ct);
        }
        return ToProfile(user);
    }

    /// <summary>Always succeeds, whether or not the e-mail exists, so the endpoint cannot be used to find accounts.</summary>
    public async Task ForgotPasswordAsync(ForgotPasswordRequest req, CancellationToken ct)
    {
        var emailAddr = (req.Email ?? "").Trim().ToLowerInvariant();
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == emailAddr, ct);
        if (user is null) return;
        var since = clock.Now.AddMinutes(-1);
        if (await db.EmailTokens.AnyAsync(t => t.UserId == user.Id && t.Purpose == EmailTokenPurposes.ResetPassword && t.CreatedAt > since, ct))
            return;
        var code = Secrets.NewCode();
        db.EmailTokens.Add(NewEmailToken(user.Id, EmailTokenPurposes.ResetPassword, code, clock.Now));
        await db.SaveChangesAsync(ct);
        await email.SendAsync(user.Email, "Reset your password", $"Your password reset code is {code}. It expires in 30 minutes. If you did not ask for this, ignore this e-mail.", ct);
    }

    public async Task ResetPasswordAsync(ResetPasswordRequest req, CancellationToken ct)
    {
        ValidatePassword(req.NewPassword);
        var emailAddr = (req.Email ?? "").Trim().ToLowerInvariant();
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == emailAddr, ct)
            ?? throw AppError.Validation("The code is wrong or has expired.");
        await UseCodeAsync(user.Id, EmailTokenPurposes.ResetPassword, req.Code, ct);
        user.PasswordHash = hasher.Hash(req.NewPassword);
        user.EmailConfirmedAt ??= clock.Now; // receiving the code proves the address
        user.UpdatedAt = clock.Now;
        await db.SaveChangesAsync(ct);
        // A password reset signs out every phone.
        var now = clock.Now;
        await db.RefreshTokens.Where(t => t.UserId == user.Id && t.RevokedAt == null)
            .ExecuteUpdateAsync(s => s.SetProperty(t => t.RevokedAt, now), ct);
    }

    public static IEnumerable<StopType> BuiltInStopTypes(Guid userId, DateTimeOffset now)
    {
        yield return new StopType
        {
            Id = Guid.CreateVersion7(), UserId = userId, Name = "Delivery", Kind = StopKinds.Delivery, BuiltIn = true,
            Color = "#1E88E5", SortOrder = 0, CreatedAt = now, UpdatedAt = now,
        };
        yield return new StopType
        {
            Id = Guid.CreateVersion7(), UserId = userId, Name = "Pickup", Kind = StopKinds.Pickup, BuiltIn = true,
            Color = "#F4511E", SortOrder = 1, CreatedAt = now, UpdatedAt = now,
        };
    }

    private async Task UseCodeAsync(Guid userId, string purpose, string? code, CancellationToken ct)
    {
        var now = clock.Now;
        var tokens = await db.EmailTokens
            .Where(t => t.UserId == userId && t.Purpose == purpose && t.UsedAt == null && t.ExpiresAt > now)
            .ToListAsync(ct);
        var hash = Secrets.Sha256($"{userId}:{(code ?? "").Trim()}");
        var match = tokens.FirstOrDefault(t => t.TokenHash == hash);
        if (match is null)
        {
            // Five wrong tries burn every open code, so a 6-digit code cannot be guessed.
            foreach (var t in tokens) t.ExpiresAt = t.ExpiresAt.AddMinutes(-6); // each wrong try costs 6 of 30 minutes
            await db.SaveChangesAsync(ct);
            throw AppError.Validation("The code is wrong or has expired.");
        }
        foreach (var t in tokens) t.UsedAt = now;
    }

    private EmailToken NewEmailToken(Guid userId, string purpose, string code, DateTimeOffset now) => new()
    {
        Id = Guid.CreateVersion7(), UserId = userId, Purpose = purpose, TokenHash = Secrets.Sha256($"{userId}:{code}"),
        CreatedAt = now, ExpiresAt = now + CodeLifetime,
    };

    private async Task<AuthResult> IssueAsync(User user, string? deviceName, Guid familyId, CancellationToken ct, RefreshToken? replacing = null, RefreshToken? lost = null)
    {
        var now = clock.Now;
        var raw = Secrets.NewToken();
        var rt = new RefreshToken
        {
            Id = Guid.CreateVersion7(), UserId = user.Id, TokenHash = Secrets.Sha256(raw), FamilyId = familyId,
            DeviceName = (deviceName ?? "").Trim() is var d && d.Length > 80 ? d[..80] : (deviceName ?? "").Trim(),
            CreatedAt = now, ExpiresAt = now + RefreshLifetime,
        };
        db.RefreshTokens.Add(rt);
        if (replacing is not null) replacing.ReplacedById = rt.Id;
        if (lost is not null) (lost.RevokedAt, lost.ReplacedById) = (now, rt.Id);
        await db.SaveChangesAsync(ct);
        if (replacing is null) await EnforceDeviceLimitAsync(user.Id, familyId, ct);
        var (access, expiresIn) = tokens.Issue(user);
        return new AuthResult(access, expiresIn, raw, ToProfile(user));
    }

    /// <summary>
    /// A new sign-in beyond the plan's phone limit signs out the phones used least recently (their refresh stops
    /// working; the sign-in screen explains why).
    /// </summary>
    private async Task EnforceDeviceLimitAsync(Guid userId, Guid newFamily, CancellationToken ct)
    {
        var limit = plans.DevicesFor((await plans.StatusAsync(userId, ct)).Plan);
        var now = clock.Now;
        var families = await db.RefreshTokens.Where(t => t.UserId == userId && t.RevokedAt == null && t.ExpiresAt > now && t.FamilyId != newFamily)
            .GroupBy(t => t.FamilyId).Select(g => new { Family = g.Key, LastUsed = g.Max(t => t.CreatedAt) }).ToListAsync(ct);
        var extra = families.Count + 1 - limit;
        if (extra <= 0) return;
        var revoke = families.OrderBy(f => f.LastUsed).Take(extra).Select(f => f.Family).ToList();
        await db.RefreshTokens.Where(t => t.UserId == userId && revoke.Contains(t.FamilyId) && t.RevokedAt == null)
            .ExecuteUpdateAsync(x => x.SetProperty(t => t.RevokedAt, now), ct);
    }

    private static ProfileDto ToProfile(User u) =>
        new(u.Id, u.Email, u.DisplayName, u.CountryCode, u.ThemeMode, u.EmailConfirmedAt is not null);

    private static string NormalizeEmail(string? raw)
    {
        var e = (raw ?? "").Trim().ToLowerInvariant();
        if (e.Length is < 3 or > 254 || !MailAddress.TryCreate(e, out var parsed) || parsed.Address != e || !e.Contains('.'))
            throw AppError.Validation("Enter a valid e-mail address.");
        return e;
    }

    private static void ValidatePassword(string? p)
    {
        if (p is null || p.Length < MinPasswordLength) throw AppError.Validation($"Password must be at least {MinPasswordLength} characters.");
        if (p.Length > 200) throw AppError.Validation("Password is too long.");
    }

    // PBKDF2 hash of a random string; used only to spend the same time when an e-mail is unknown.
    internal const string DummyHash = "v1.600000.AAAAAAAAAAAAAAAAAAAAAA==.AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
}
