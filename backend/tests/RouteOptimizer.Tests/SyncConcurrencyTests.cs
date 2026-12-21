namespace RouteOptimizer.Tests;

using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.Hosting;
using Microsoft.Extensions.Configuration;

/// <summary>
/// Runs against a real PostgreSQL when ROUTEOPT_TEST_PG is set (a THROW-AWAY database: tables are created in it).
/// Checks the property offline sync depends on: a phone pulling while other phones push never skips a row.
/// </summary>
public class SyncConcurrencyTests
{
    private static readonly string? Cs = Environment.GetEnvironmentVariable("ROUTEOPT_TEST_PG");

    private sealed class Factory : WebApplicationFactory<Program>
    {
        protected override void ConfigureWebHost(Microsoft.AspNetCore.Hosting.IWebHostBuilder b)
        {
            b.UseEnvironment("Development");
            b.ConfigureAppConfiguration((_, c) => c.AddInMemoryCollection(new Dictionary<string, string?> { ["ConnectionStrings:Db"] = Cs }));
        }
    }

    [Fact]
    public async Task Pulling_during_parallel_pushes_misses_nothing()
    {
        if (Cs is null) return; // skipped without a database
        await using var f = new Factory();
        var http = f.CreateClient();
        var reg = await http.PostAsJsonAsync("/v1/auth/register", new { email = $"c{Guid.NewGuid():N}@example.com", password = "password123" });
        var token = (await reg.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("accessToken").GetString();
        http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        // Many stops on one route: needs a paid plan (Development accepts test purchase tokens).
        (await http.PostAsJsonAsync("/v1/billing/google", new { productId = "lite_monthly", purchaseToken = $"test:lite:{Guid.NewGuid()}" })).EnsureSuccessStatusCode();

        var routeId = Guid.NewGuid();
        (await http.PostAsJsonAsync("/v1/sync/push", new { mutations = new[] { new { id = Guid.NewGuid(), entity = "route", op = "upsert", entityId = routeId, fields = new Dictionary<string, object> { ["name"] = "R", ["routeDate"] = "2026-12-22" } } } })).EnsureSuccessStatusCode();

        const int writers = 4, perWriter = 25;
        var expected = new HashSet<Guid>();
        var pushes = Enumerable.Range(0, writers).Select(async w =>
        {
            var c = f.CreateClient();
            c.DefaultRequestHeaders.Authorization = http.DefaultRequestHeaders.Authorization;
            for (var i = 0; i < perWriter; i++)
            {
                var id = Guid.NewGuid();
                lock (expected) expected.Add(id);
                var res = await c.PostAsJsonAsync("/v1/sync/push", new { mutations = new[] { new { id = Guid.NewGuid(), entity = "stop", op = "upsert", entityId = id, fields = new Dictionary<string, object> { ["routeId"] = routeId, ["sequence"] = i } } } });
                res.EnsureSuccessStatusCode();
            }
        }).ToList();

        var seen = new HashSet<Guid>();
        long cursor = 0;
        var done = Task.WhenAll(pushes);
        while (true)
        {
            var finished = done.IsCompleted;
            var page = await http.GetFromJsonAsync<JsonElement>($"/v1/sync/pull?since={cursor}&limit=7");
            foreach (var s in page.GetProperty("stops").EnumerateArray()) seen.Add(s.GetProperty("id").GetGuid());
            cursor = page.GetProperty("cursor").GetInt64();
            if (finished && !page.GetProperty("hasMore").GetBoolean()) break;
        }
        await done;
        Assert.Equal(writers * perWriter, expected.Count);
        Assert.Empty(expected.Except(seen));
    }
}
