namespace RouteOptimizer.Infrastructure.Email;

using System.Net;
using System.Net.Mail;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Common;

public sealed class SmtpOptions
{
    public string Host { get; set; } = "";
    public int Port { get; set; } = 587;
    public string User { get; set; } = "";
    public string Password { get; set; } = "";
    public string From { get; set; } = "";
    public bool UseSsl { get; set; } = true;
}

/// <summary>Development only: writes the e-mail to the log instead of sending it.</summary>
public sealed class LogEmailSender(ILogger<LogEmailSender> log) : IEmailSender
{
    public Task SendAsync(string to, string subject, string body, CancellationToken ct = default)
    {
        log.LogWarning("DEV E-MAIL to {To}: {Subject} | {Body}", to, subject, body);
        return Task.CompletedTask;
    }
}

public sealed class SmtpEmailSender(IOptions<SmtpOptions> options, ILogger<SmtpEmailSender> log) : IEmailSender
{
    public async Task SendAsync(string to, string subject, string body, CancellationToken ct = default)
    {
        var o = options.Value;
        using var client = new SmtpClient(o.Host, o.Port) { EnableSsl = o.UseSsl };
        if (o.User.Length > 0) client.Credentials = new NetworkCredential(o.User, o.Password);
        using var msg = new MailMessage(o.From, to, subject, body);
        try
        {
            await client.SendMailAsync(msg, ct);
        }
        catch (SmtpException ex)
        {
            // The address is never logged (customer data); the failure is.
            log.LogError(ex, "Sending e-mail '{Subject}' failed", subject);
            throw new AppError("email_failed", "The e-mail could not be sent. Try again in a minute.", 503);
        }
    }
}

public sealed class SystemClock : IClock
{
    public DateTimeOffset Now => DateTimeOffset.UtcNow;
}
