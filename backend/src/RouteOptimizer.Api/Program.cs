using System.Security.Claims;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.IdentityModel.Tokens;
using RouteOptimizer.Api.Endpoints;
using RouteOptimizer.Api.Security;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Geocoding;
using RouteOptimizer.Infrastructure;
using RouteOptimizer.Infrastructure.Persistence;

var builder = WebApplication.CreateBuilder(args);
var dev = builder.Environment.IsDevelopment();

// Never log request bodies or query strings: addresses and names are customer data.
builder.Logging.AddFilter("Microsoft.AspNetCore", LogLevel.Warning);
builder.Logging.AddFilter("Microsoft.EntityFrameworkCore.Database.Command", LogLevel.Warning);

builder.Services.AddInfrastructure(builder.Configuration, dev);
builder.Services.Configure<MapOptions>(builder.Configuration.GetSection("Map"));

var jwt = builder.Configuration.GetSection("Jwt").Get<JwtOptions>() ?? new JwtOptions();
var jwtKey = new JwtKey(jwt, dev);
builder.Services.AddSingleton(jwt);
builder.Services.AddSingleton(jwtKey);
builder.Services.AddSingleton<IAccessTokenIssuer, JwtAccessTokenIssuer>();

builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer(o =>
{
    o.MapInboundClaims = false;
    o.TokenValidationParameters = new TokenValidationParameters
    {
        ValidIssuer = jwt.Issuer,
        ValidAudience = jwt.Audience,
        IssuerSigningKey = jwtKey.Key,
        ValidAlgorithms = [SecurityAlgorithms.EcdsaSha256],
        ClockSkew = TimeSpan.FromSeconds(30),
        NameClaimType = "sub",
    };
});
builder.Services.AddAuthorization();

var authPerFiveMinutes = builder.Configuration.GetValue("RateLimits:AuthPerFiveMinutes", 20);
var refreshPerFiveMinutes = builder.Configuration.GetValue("RateLimits:RefreshPerFiveMinutes", 600);
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = 429;
    static string Ip(HttpContext c) => c.Connection.RemoteIpAddress?.ToString() ?? "unknown";
    o.AddPolicy("auth", c => RateLimitPartition.GetSlidingWindowLimiter(Ip(c), _ => new SlidingWindowRateLimiterOptions
        { PermitLimit = authPerFiveMinutes, Window = TimeSpan.FromMinutes(5), SegmentsPerWindow = 5 }));
    // Phones renew their sign-in by themselves, and many can share one address (a depot's Wi-Fi, a mobile network), so
    // renewals must not use up the tries for signing in. The tokens are random and far too long to guess.
    o.AddPolicy("refresh", c => RateLimitPartition.GetSlidingWindowLimiter(Ip(c), _ => new SlidingWindowRateLimiterOptions
        { PermitLimit = refreshPerFiveMinutes, Window = TimeSpan.FromMinutes(5), SegmentsPerWindow = 5 }));
    o.AddPolicy("geocode", c => RateLimitPartition.GetTokenBucketLimiter(c.User.FindFirstValue("sub") ?? Ip(c), _ => new TokenBucketRateLimiterOptions
        { TokenLimit = 30, TokensPerPeriod = 5, ReplenishmentPeriod = TimeSpan.FromSeconds(1) }));
    // Optimising is CPU-heavy: a few per minute per driver is plenty.
    o.AddPolicy("optimize", c => RateLimitPartition.GetTokenBucketLimiter(c.User.FindFirstValue("sub") ?? Ip(c), _ => new TokenBucketRateLimiterOptions
        { TokenLimit = 10, TokensPerPeriod = 1, ReplenishmentPeriod = TimeSpan.FromSeconds(10) }));
    // Crash reports: a crash loop on one phone must not flood the table.
    o.AddPolicy("diagnostics", c => RateLimitPartition.GetTokenBucketLimiter(Ip(c), _ => new TokenBucketRateLimiterOptions
        { TokenLimit = 20, TokensPerPeriod = 1, ReplenishmentPeriod = TimeSpan.FromMinutes(1) }));
});

builder.Services.Configure<ForwardedHeadersOptions>(o =>
{
    // The API runs behind Caddy on the same Docker network.
    o.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;
    o.KnownIPNetworks.Clear();
    o.KnownProxies.Clear();
});
builder.Services.ConfigureHttpJsonOptions(o => o.SerializerOptions.PropertyNamingPolicy = System.Text.Json.JsonNamingPolicy.CamelCase);

var app = builder.Build();

if (builder.Configuration.GetValue("Database:MigrateOnStart", true))
    await app.Services.GetRequiredService<MigrationRunner>().RunAsync();

app.UseForwardedHeaders();
// Expected errors (bad input, sign-in, search down) are answered quietly; only real failures are logged (below).
app.UseExceptionHandler(new ExceptionHandlerOptions
{
    SuppressDiagnosticsCallback = _ => true,
    ExceptionHandler = async ctx =>
{
    var ex = ctx.Features.Get<IExceptionHandlerFeature>()?.Error;
    (int status, string code, string message) = ex switch
    {
        AppError a => (a.Status, a.Code, a.Message),
        GeocodeUnavailableException g => (503, "geocode_unavailable", g.Message),
        RouteOptimizer.Application.Navigation.DirectionsUnavailableException d => (503, "directions_unavailable", d.Message),
        BadHttpRequestException b => (400, "bad_request", "The request could not be read."),
        _ => (500, "server_error", "Something went wrong on the server."),
    };
    if (status == 500) app.Logger.LogError(ex, "Unhandled error on {Path}", ctx.Request.Path);
    ctx.Response.StatusCode = status;
    await ctx.Response.WriteAsJsonAsync(new { error = code, message });
},
});
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));
app.MapAuth();
app.MapSync();
app.MapMaps();
app.MapOptimize();
app.MapImport();
app.MapVoice();
app.MapNavigation();
app.MapPod();
app.MapBilling();
app.MapTransfers();
app.MapAccount();
app.MapDiagnostics();

app.Run();

public partial class Program;
