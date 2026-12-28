namespace RouteOptimizer.Tests;

using System.Data.Common;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using RouteOptimizer.Infrastructure.Persistence;

/// <summary>
/// Things that must not cost a driver their work: a lost answer, an unreadable character, an unlucky moment to sync.
/// Runs against a real PostgreSQL when ROUTEOPT_TEST_PG is set (a THROW-AWAY database: tables are created in it).
/// </summary>
public class SyncRecoveryTests
{
    private static readonly string? Cs = Environment.GetEnvironmentVariable("ROUTEOPT_TEST_PG");

    /// <summary>Runs <see cref="BeforeStops"/> once, just before the next query that reads stops.</summary>
    private sealed class Pause : DbCommandInterceptor
    {
        public Func<Task>? BeforeStops;

        public override async ValueTask<InterceptionResult<DbDataReader>> ReaderExecutingAsync(
            DbCommand command, CommandEventData data, InterceptionResult<DbDataReader> result, CancellationToken ct = default)
        {
            if (BeforeStops is { } run && command.CommandText.Contains("FROM stops"))
            {
                BeforeStops = null;
                await run();
            }
            return result;
        }
    }

    private sealed class Factory(Pause? pause = null) : WebApplicationFactory<Program>
    {
        protected override void ConfigureWebHost(IWebHostBuilder b)
        {
            b.UseEnvironment("Development");
            b.ConfigureAppConfiguration((_, c) => c.AddInMemoryCollection(new Dictionary<string, string?> { ["ConnectionStrings:Db"] = Cs }));
            if (pause is not null) b.ConfigureServices(s => s.ConfigureDbContext<AppDbContext>(o => o.AddInterceptors(pause)));
        }
    }

    /// <summary>Registers a driver, signs the client in and returns the refresh token.</summary>
    private static async Task<string> SignUpAsync(HttpClient http)
    {
        var res = await http.PostAsJsonAsync("/v1/auth/register", new { email = $"r{Guid.NewGuid():N}@example.com", password = "password123" });
        var body = await res.Content.ReadFromJsonAsync<JsonElement>();
        http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", body.GetProperty("accessToken").GetString());
        return body.GetProperty("refreshToken").GetString()!;
    }

    private static async Task<(HttpStatusCode Status, string Token)> RefreshAsync(HttpClient http, string token)
    {
        var res = await http.PostAsJsonAsync("/v1/auth/refresh", new { refreshToken = token });
        var body = await res.Content.ReadFromJsonAsync<JsonElement>();
        return (res.StatusCode, res.IsSuccessStatusCode ? body.GetProperty("refreshToken").GetString()! : "");
    }

    private static object Upsert(string entity, Guid id, object fields) => new { id = Guid.NewGuid(), entity, op = "upsert", entityId = id, fields };

    [Fact]
    public async Task A_phone_that_lost_the_answer_can_refresh_again()
    {
        if (Cs is null) return; // skipped without a database
        await using var f = new Factory();
        var http = f.CreateClient();
        var held = await SignUpAsync(http);

        // The answer is lost twice in a row; the phone still only has the first token.
        Assert.Equal(HttpStatusCode.OK, (await RefreshAsync(http, held)).Status);
        Assert.Equal(HttpStatusCode.OK, (await RefreshAsync(http, held)).Status);
        var third = await RefreshAsync(http, held);
        Assert.Equal(HttpStatusCode.OK, third.Status);
        Assert.Equal(HttpStatusCode.OK, (await RefreshAsync(http, third.Token)).Status);
    }

    [Fact]
    public async Task A_stolen_token_still_ends_the_sign_in()
    {
        if (Cs is null) return;
        await using var f = new Factory();
        var http = f.CreateClient();

        // The new token was used, so the old one can only be a copy.
        var old = await SignUpAsync(http);
        var second = (await RefreshAsync(http, old)).Token;
        var third = (await RefreshAsync(http, second)).Token;
        Assert.Equal(HttpStatusCode.Unauthorized, (await RefreshAsync(http, old)).Status);
        Assert.Equal(HttpStatusCode.Unauthorized, (await RefreshAsync(http, third)).Status);

        // A thief uses the old token before the phone uses its new one: the phone's next refresh ends both.
        old = await SignUpAsync(http);
        var phone = (await RefreshAsync(http, old)).Token;
        var thief = (await RefreshAsync(http, old)).Token;
        Assert.Equal(HttpStatusCode.Unauthorized, (await RefreshAsync(http, phone)).Status);
        Assert.Equal(HttpStatusCode.Unauthorized, (await RefreshAsync(http, thief)).Status);
    }

    [Fact]
    public async Task An_old_token_does_not_work_after_signing_out()
    {
        if (Cs is null) return;
        await using var f = new Factory();
        var http = f.CreateClient();
        var old = await SignUpAsync(http);
        var current = (await RefreshAsync(http, old)).Token;
        (await http.PostAsJsonAsync("/v1/auth/logout", new { refreshToken = current })).EnsureSuccessStatusCode();
        Assert.Equal(HttpStatusCode.Unauthorized, (await RefreshAsync(http, old)).Status);
    }

    [Fact]
    public async Task Characters_that_cannot_be_stored_are_dropped()
    {
        if (Cs is null) return;
        await using var f = new Factory();
        var http = f.CreateClient();
        await SignUpAsync(http);
        Guid route = Guid.NewGuid(), nul = Guid.NewGuid(), half = Guid.NewGuid(), status = Guid.NewGuid();
        var json = JsonSerializer.Serialize(new
        {
            mutations = new[]
            {
                Upsert("route", route, new { name = "R", routeDate = "2026-12-28" }),
                Upsert("stop", nul, new { routeId = route, notes = "gate_NUL_ code", address = new { line1 = "1_NUL_ George St" } }),
                // Half an emoji, next to a whole one and a backslash that only looks like the start of an escape.
                Upsert("stop", half, new { routeId = route, notes = "a_HALF_b _WHOLE_ _SLASH_" }),
                Upsert("stop", status, new { routeId = route, status = "_HALF_" }),
            },
        }).Replace("_NUL_", @"\u0000").Replace("_HALF_", @"\ud83d").Replace("_WHOLE_", @"\ud83d\ude00").Replace("_SLASH_", @"\\ud83d");

        var res = await http.PostAsync("/v1/sync/push", new StringContent(json, Encoding.UTF8, "application/json"));
        Assert.Equal(HttpStatusCode.OK, res.StatusCode);
        var results = (await res.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("results").EnumerateArray().Select(r => r.GetProperty("status").GetString());
        Assert.Equal(["applied", "applied", "applied", "rejected"], results);

        var pull = await http.GetFromJsonAsync<JsonElement>("/v1/sync/pull?since=0");
        var stops = pull.GetProperty("stops").EnumerateArray().ToDictionary(s => s.GetProperty("id").GetGuid());
        Assert.Equal("gate code", stops[nul].GetProperty("notes").GetString());
        Assert.Equal("1 George St", stops[nul].GetProperty("address").GetProperty("line1").GetString());
        Assert.Equal("ab \U0001F600 \\ud83d", stops[half].GetProperty("notes").GetString());
    }

    [Fact]
    public async Task A_route_uploaded_during_a_download_is_not_missed()
    {
        if (Cs is null) return;
        var pause = new Pause();
        await using var f = new Factory(pause);
        var http = f.CreateClient();
        await SignUpAsync(http);
        Guid route = Guid.NewGuid(), stop = Guid.NewGuid();
        pause.BeforeStops = async () => (await http.PostAsJsonAsync("/v1/sync/push", new
        {
            mutations = new[] { Upsert("route", route, new { name = "R", routeDate = "2026-12-28" }), Upsert("stop", stop, new { routeId = route }) },
        })).EnsureSuccessStatusCode();

        var first = await http.GetFromJsonAsync<JsonElement>("/v1/sync/pull?since=0");
        Assert.Null(pause.BeforeStops); // the upload did land in the middle
        var second = await http.GetFromJsonAsync<JsonElement>($"/v1/sync/pull?since={first.GetProperty("cursor").GetInt64()}");

        IEnumerable<Guid> Ids(string list) => new[] { first, second }.SelectMany(p => p.GetProperty(list).EnumerateArray()).Select(x => x.GetProperty("id").GetGuid());
        Assert.Contains(route, Ids("routes"));
        Assert.Contains(stop, Ids("stops"));
    }
}
