namespace RouteOptimizer.Api.Security;

using System.Security.Claims;
using System.Security.Cryptography;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Domain.Entities;

public sealed class JwtOptions
{
    public string Issuer { get; set; } = "routeoptimizer";
    public string Audience { get; set; } = "routeoptimizer-app";
    /// <summary>EC P-256 private key in PEM. Generate with: openssl ecparam -name prime256v1 -genkey -noout</summary>
    public string PrivateKeyPem { get; set; } = "";
    public string PrivateKeyFile { get; set; } = "";
    public int AccessMinutes { get; set; } = 15;
}

/// <summary>Holds the ES256 signing key. In Development a throw-away key is made at start if none is configured.</summary>
public sealed class JwtKey
{
    public ECDsaSecurityKey Key { get; }

    public JwtKey(JwtOptions o, bool development)
    {
        var pem = o.PrivateKeyPem;
        if (pem.Length == 0 && o.PrivateKeyFile.Length > 0) pem = File.ReadAllText(o.PrivateKeyFile);
        var ec = ECDsa.Create();
        if (pem.Length > 0) ec.ImportFromPem(pem);
        else if (development) ec.GenerateKey(ECCurve.NamedCurves.nistP256);
        else throw new InvalidOperationException("Jwt:PrivateKeyPem or Jwt:PrivateKeyFile must be set outside Development.");
        Key = new ECDsaSecurityKey(ec) { KeyId = "k1" };
    }
}

public sealed class JwtAccessTokenIssuer(JwtOptions options, JwtKey key, IClock clock) : IAccessTokenIssuer
{
    public (string Token, int ExpiresInSeconds) Issue(User user)
    {
        var now = clock.Now.UtcDateTime;
        var lifetime = TimeSpan.FromMinutes(options.AccessMinutes);
        var token = new JsonWebTokenHandler().CreateToken(new SecurityTokenDescriptor
        {
            Issuer = options.Issuer,
            Audience = options.Audience,
            Subject = new ClaimsIdentity([new Claim(JwtRegisteredClaimNames.Sub, user.Id.ToString())]),
            IssuedAt = now,
            NotBefore = now,
            Expires = now + lifetime,
            SigningCredentials = new SigningCredentials(key.Key, SecurityAlgorithms.EcdsaSha256),
        });
        return (token, (int)lifetime.TotalSeconds);
    }
}

public static class UserExtensions
{
    public static Guid UserId(this ClaimsPrincipal p) =>
        Guid.Parse(p.FindFirstValue(JwtRegisteredClaimNames.Sub) ?? p.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? throw new UnauthorizedAccessException());
}
