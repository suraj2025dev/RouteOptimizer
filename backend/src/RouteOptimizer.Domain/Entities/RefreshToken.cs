namespace RouteOptimizer.Domain.Entities;

/// <summary>A long-lived sign-in for one phone. Only a SHA-256 hash of the token is stored.</summary>
public class RefreshToken
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string TokenHash { get; set; } = "";
    public string DeviceName { get; set; } = "";
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset ExpiresAt { get; set; }
    public DateTimeOffset? RevokedAt { get; set; }
    /// <summary>Set when the token was exchanged for a new one. Re-using an exchanged token revokes the whole family.</summary>
    public Guid? ReplacedById { get; set; }
    public Guid FamilyId { get; set; }
}

/// <summary>One-time code sent by e-mail (confirm address, reset password). Only a hash is stored.</summary>
public class EmailToken
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string Purpose { get; set; } = "";
    public string TokenHash { get; set; } = "";
    public DateTimeOffset ExpiresAt { get; set; }
    public DateTimeOffset? UsedAt { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
}

public static class EmailTokenPurposes
{
    public const string Confirm = "confirm";
    public const string ResetPassword = "reset";
}
