namespace RouteOptimizer.Domain.Entities;

public class User
{
    public Guid Id { get; set; }
    public string Email { get; set; } = "";
    public string PasswordHash { get; set; } = "";
    public string DisplayName { get; set; } = "";
    /// <summary>ISO 3166-1 alpha-2 code of the driver's working country (NP or AU). Biases search and address format.</summary>
    public string CountryCode { get; set; } = "NP";
    /// <summary>auto (sunrise/sunset), light or dark.</summary>
    public string ThemeMode { get; set; } = ThemeModes.Auto;
    public DateTimeOffset? EmailConfirmedAt { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset UpdatedAt { get; set; }
}

public static class ThemeModes
{
    public const string Auto = "auto";
    public const string Light = "light";
    public const string Dark = "dark";
    public static readonly string[] All = [Auto, Light, Dark];
}
