namespace RouteOptimizer.Infrastructure;

using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using RouteOptimizer.Application.Auth;
using RouteOptimizer.Application.Common;
using RouteOptimizer.Application.Geocoding;
using RouteOptimizer.Application.Optimization;
using RouteOptimizer.Application.Navigation;
using RouteOptimizer.Application.Sync;
using RouteOptimizer.Infrastructure.Auth;
using RouteOptimizer.Infrastructure.Email;
using RouteOptimizer.Infrastructure.Geocoding;
using RouteOptimizer.Infrastructure.Persistence;
using RouteOptimizer.Infrastructure.Routing;
using RouteOptimizer.Infrastructure.Voice;
using RouteOptimizer.Application.Voice;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration config, bool development)
    {
        var cs = config.GetConnectionString("Db") ?? throw new InvalidOperationException("ConnectionStrings:Db is not set.");
        var dataSource = new NpgsqlDataSourceBuilder(cs).EnableDynamicJson().Build();
        services.AddSingleton(dataSource);
        services.AddDbContext<AppDbContext>(o => o.UseNpgsql(dataSource));
        services.AddScoped<IAppDb>(sp => sp.GetRequiredService<AppDbContext>());
        services.AddSingleton<MigrationRunner>();

        services.AddSingleton<IClock, SystemClock>();
        services.AddSingleton<IPasswordHasher, Pbkdf2PasswordHasher>();

        services.Configure<SmtpOptions>(config.GetSection("Smtp"));
        services.Configure<RouteOptimizer.Application.Diagnostics.AlertOptions>(config.GetSection("Alerts"));
        if (string.IsNullOrWhiteSpace(config["Smtp:Host"]))
        {
            // Smtp:Disabled=true lets a first deployment run before an e-mail provider is chosen: codes go to the log.
            if (!development && !config.GetValue<bool>("Smtp:Disabled"))
                throw new InvalidOperationException("Smtp:Host must be set outside Development (sign-up and password reset send e-mail). Set Smtp__Disabled=true to log codes instead for now.");
            services.AddSingleton<IEmailSender, LogEmailSender>();
        }
        else services.AddSingleton<IEmailSender, SmtpEmailSender>();

        services.Configure<PhotonOptions>(config.GetSection("Geocoding:Photon"));
        services.AddHttpClient<IGeocoder, PhotonGeocoder>();

        services.Configure<ValhallaOptions>(config.GetSection("Routing:Valhalla"));
        services.AddHttpClient<ITravelMatrixProvider, ValhallaMatrixProvider>();
        services.AddScoped<IRouteSolver, OrToolsRouteSolver>();
        services.AddHttpClient<IDirectionsProvider, ValhallaDirectionsProvider>();

        services.Configure<TranscriptionOptions>(config.GetSection("Voice:Transcription"));
        services.Configure<VoiceStorageOptions>(config.GetSection("Voice"));
        services.AddHttpClient<ITranscriber, OpenAiCompatibleTranscriber>(c => c.Timeout = Timeout.InfiniteTimeSpan);
        services.AddSingleton<IVoiceStorage, FileVoiceStorage>();
        services.AddScoped<VoiceService>();
        services.Configure<PodStorageOptions>(config.GetSection("Pod"));
        services.AddSingleton<RouteOptimizer.Application.Delivery.IPodStorage, FilePodStorage>();
        services.AddScoped<RouteOptimizer.Application.Delivery.PodService>();

        services.Configure<RouteOptimizer.Application.Billing.PlanLimitOptions>(config.GetSection("Plans"));
        services.Configure<RouteOptimizer.Infrastructure.Billing.GooglePlayOptions>(config.GetSection("Billing:GooglePlay"));
        if (!development && config.GetValue<bool>("Billing:GooglePlay:AllowTestTokens"))
            throw new InvalidOperationException("Billing:GooglePlay:AllowTestTokens is for Development only (it unlocks paid plans for free).");
        services.AddSingleton<RouteOptimizer.Infrastructure.Billing.GooglePlayToken>();
        services.AddHttpClient<RouteOptimizer.Application.Billing.IGooglePlayClient, RouteOptimizer.Infrastructure.Billing.GooglePlayClient>();
        services.AddScoped<RouteOptimizer.Application.Billing.PlanService>();
        services.AddScoped<RouteOptimizer.Application.Transfers.IStopQuota>(sp => sp.GetRequiredService<RouteOptimizer.Application.Billing.PlanService>());
        services.AddScoped<RouteOptimizer.Application.Billing.BillingService>();
        services.AddScoped<RouteOptimizer.Application.Transfers.TransferService>();

        services.AddScoped<AuthService>();
        services.AddScoped<AccountService>();
        services.AddScoped<RouteOptimizer.Application.Diagnostics.CrashService>();
        services.AddScoped<SyncService>();
        services.AddScoped<GeocodeService>();
        return services;
    }
}
