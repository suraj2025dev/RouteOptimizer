namespace RouteOptimizer.Application.Common;

using System.Security.Cryptography;
using System.Text;

public static class Secrets
{
    /// <summary>A URL-safe random token with 256 bits of entropy.</summary>
    public static string NewToken() =>
        Convert.ToBase64String(RandomNumberGenerator.GetBytes(32)).TrimEnd('=').Replace('+', '-').Replace('/', '_');

    /// <summary>A 6-digit code for e-mails, easy to type on a phone.</summary>
    public static string NewCode() => RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6");

    public static string Sha256(string value) => Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(value)));
}
