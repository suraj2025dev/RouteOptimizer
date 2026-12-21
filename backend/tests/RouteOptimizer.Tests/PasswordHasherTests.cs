namespace RouteOptimizer.Tests;

using RouteOptimizer.Infrastructure.Auth;

public class PasswordHasherTests
{
    [Fact]
    public void Round_trips_and_rejects_wrong_or_malformed()
    {
        var h = new Pbkdf2PasswordHasher();
        var hash = h.Hash("correct horse");
        Assert.True(h.Verify("correct horse", hash));
        Assert.False(h.Verify("Correct horse", hash));
        Assert.False(h.Verify("x", "garbage"));
        Assert.False(h.Verify("x", "v1.10.@@@.@@@"));
        Assert.NotEqual(hash, h.Hash("correct horse")); // salted
    }
}
