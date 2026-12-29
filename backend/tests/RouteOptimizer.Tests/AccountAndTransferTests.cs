namespace RouteOptimizer.Tests;

using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using RouteOptimizer.Application.Common;

/// <summary>
/// Signing up while e-mail is down, many phones on one address, and stops changing hands.
/// Runs against a real PostgreSQL when ROUTEOPT_TEST_PG is set (a THROW-AWAY database: tables are created in it).
/// </summary>
public class AccountAndTransferTests
{
    private static readonly string? Cs = Environment.GetEnvironmentVariable("ROUTEOPT_TEST_PG");

    private sealed class BrokenEmail : IEmailSender
    {
        public Task SendAsync(string to, string subject, string body, CancellationToken ct = default) =>
            throw new AppError("email_failed", "The e-mail could not be sent. Try again in a minute.", 503);
    }

    private sealed class Factory(bool brokenEmail = false) : WebApplicationFactory<Program>
    {
        protected override void ConfigureWebHost(IWebHostBuilder b)
        {
            b.UseEnvironment("Development");
            b.UseSetting("RateLimits:AuthPerFiveMinutes", "20");
            b.ConfigureAppConfiguration((_, c) => c.AddInMemoryCollection(new Dictionary<string, string?> { ["ConnectionStrings:Db"] = Cs }));
            if (brokenEmail) b.ConfigureServices(s => s.AddSingleton<IEmailSender, BrokenEmail>());
        }
    }

    /// <summary>A signed-in driver on the Standard plan.</summary>
    private static async Task<HttpClient> DriverAsync(Factory f)
    {
        var http = f.CreateClient();
        var res = await http.PostAsJsonAsync("/v1/auth/register", new { email = $"t{Guid.NewGuid():N}@example.com", password = "password123" });
        var token = (await res.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("accessToken").GetString();
        http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        (await http.PostAsJsonAsync("/v1/billing/google", new { productId = "standard_monthly", purchaseToken = $"test:standard:{Guid.NewGuid()}" })).EnsureSuccessStatusCode();
        return http;
    }

    private static async Task PushAsync(HttpClient http, params (string Entity, Guid Id, object Fields)[] rows)
    {
        var res = await http.PostAsJsonAsync("/v1/sync/push", new { mutations = rows.Select(r => new { id = Guid.NewGuid(), entity = r.Entity, op = "upsert", entityId = r.Id, fields = r.Fields }) });
        var results = (await res.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("results").EnumerateArray();
        Assert.All(results, r => Assert.Equal("applied", r.GetProperty("status").GetString()));
    }

    /// <summary>The parcels on a driver's routes, in order.</summary>
    private static async Task<List<string?>> ParcelsAsync(HttpClient http) =>
        (await http.GetFromJsonAsync<JsonElement>("/v1/sync/pull?since=0")).GetProperty("stops").EnumerateArray()
        .Where(s => !s.GetProperty("deleted").GetBoolean()).OrderBy(s => s.GetProperty("sequence").GetInt32())
        .Select(s => s.GetProperty("referenceNumber").GetString()).ToList();

    private static async Task<string> OfferAsync(HttpClient http, params Guid[] stopIds)
    {
        var res = await http.PostAsJsonAsync("/v1/transfers", new { stopIds });
        res.EnsureSuccessStatusCode();
        return (await res.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("code").GetString()!;
    }

    private static async Task<(HttpStatusCode Status, JsonElement Body)> AcceptAsync(HttpClient http, string code)
    {
        var res = await http.PostAsJsonAsync($"/v1/transfers/{code}/accept", new { });
        return (res.StatusCode, await res.Content.ReadFromJsonAsync<JsonElement>());
    }

    /// <summary>Puts stops with parcels P1, P2, ... on a new route.</summary>
    private static async Task<Guid[]> StopsAsync(HttpClient http, int count)
    {
        var route = Guid.NewGuid();
        var ids = Enumerable.Range(0, count).Select(_ => Guid.NewGuid()).ToArray();
        await PushAsync(http, [("route", route, new { name = "R", routeDate = "2026-12-29" }),
            .. ids.Select((id, i) => ("stop", id, (object)new { routeId = route, sequence = i, referenceNumber = $"P{i + 1}" }))]);
        return ids;
    }

    [Fact]
    public async Task Signing_up_works_while_email_is_down()
    {
        if (Cs is null) return; // skipped without a database
        await using var f = new Factory(brokenEmail: true);
        var res = await f.CreateClient().PostAsJsonAsync("/v1/auth/register", new { email = $"m{Guid.NewGuid():N}@example.com", password = "password123" });
        Assert.Equal(HttpStatusCode.OK, res.StatusCode);
        Assert.False((await res.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("profile").GetProperty("emailConfirmed").GetBoolean());
    }

    [Fact]
    public async Task Renewing_sign_ins_does_not_use_up_the_tries_for_signing_in()
    {
        if (Cs is null) return;
        await using var f = new Factory();
        var http = f.CreateClient();
        for (var i = 0; i < 40; i++)
            Assert.Equal(HttpStatusCode.Unauthorized, (await http.PostAsJsonAsync("/v1/auth/refresh", new { refreshToken = $"unknown-{i}" })).StatusCode);

        // Guessing passwords is still limited.
        var answers = new List<HttpStatusCode>();
        for (var i = 0; i < 21; i++) answers.Add((await http.PostAsJsonAsync("/v1/auth/login", new { email = "nobody@example.com", password = "password123" })).StatusCode);
        Assert.All(answers[..20], a => Assert.Equal(HttpStatusCode.Unauthorized, a));
        Assert.Equal(HttpStatusCode.TooManyRequests, answers[20]);
    }

    [Fact]
    public async Task A_stop_offered_twice_goes_to_one_driver()
    {
        if (Cs is null) return;
        await using var f = new Factory();
        HttpClient sender = await DriverAsync(f), first = await DriverAsync(f), second = await DriverAsync(f);
        var ids = await StopsAsync(sender, 1);
        string a = await OfferAsync(sender, ids), b = await OfferAsync(sender, ids);

        // At the same moment, so the two have to wait for each other.
        var answers = await Task.WhenAll(AcceptAsync(first, a), AcceptAsync(second, b));
        Assert.Equal([HttpStatusCode.OK, HttpStatusCode.Conflict], answers.Select(x => x.Status).Order());
        Assert.Equal("transfer_gone", answers.Single(x => x.Status == HttpStatusCode.Conflict).Body.GetProperty("error").GetString());
        Assert.Single((await ParcelsAsync(first)).Concat(await ParcelsAsync(second)));
        Assert.Empty(await ParcelsAsync(sender));
    }

    [Fact]
    public async Task Stops_delivered_after_the_offer_stay_with_the_sender()
    {
        if (Cs is null) return;
        await using var f = new Factory();
        HttpClient sender = await DriverAsync(f), receiver = await DriverAsync(f);
        var ids = await StopsAsync(sender, 3);
        var code = await OfferAsync(sender, ids);
        await PushAsync(sender, ("stop", ids[1], new { status = "delivered" }));

        Assert.Equal(2, (await receiver.GetFromJsonAsync<JsonElement>($"/v1/transfers/{code}")).GetProperty("count").GetInt32());
        var (status, body) = await AcceptAsync(receiver, code);
        Assert.Equal(HttpStatusCode.OK, status);
        Assert.Equal(2, body.GetProperty("count").GetInt32());
        Assert.Equal(["P1", "P3"], await ParcelsAsync(receiver));
        Assert.Equal(["P2"], await ParcelsAsync(sender));
    }
}
