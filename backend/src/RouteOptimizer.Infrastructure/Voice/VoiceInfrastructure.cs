namespace RouteOptimizer.Infrastructure.Voice;

using System.Net.Http.Headers;
using System.Text.Json;
using Microsoft.Extensions.Options;
using RouteOptimizer.Application.Voice;

public sealed class TranscriptionOptions
{
    /// <summary>Base URL of an OpenAI-compatible server, e.g. http://whisper:8000 (speaches / faster-whisper-server).</summary>
    public string? Endpoint { get; set; }
    public string Model { get; set; } = "Systran/faster-whisper-small";
    public string? ApiKey { get; set; }
    public int TimeoutSeconds { get; set; } = 180;
}

/// <summary>Calls POST {Endpoint}/v1/audio/transcriptions (multipart: file, model, language, prompt).</summary>
public sealed class OpenAiCompatibleTranscriber(HttpClient http, IOptions<TranscriptionOptions> options) : ITranscriber
{
    private readonly TranscriptionOptions _o = options.Value;

    public bool Enabled => !string.IsNullOrWhiteSpace(_o.Endpoint);

    public async Task<string> TranscribeAsync(Stream audio, string fileName, string? language, string? prompt, CancellationToken ct)
    {
        using var cts = CancellationTokenSource.CreateLinkedTokenSource(ct);
        cts.CancelAfter(TimeSpan.FromSeconds(_o.TimeoutSeconds));
        using var form = new MultipartFormDataContent();
        // Buffered (recordings are at most 15 MB) so the request has a Content-Length; some servers refuse chunked uploads.
        using var buffer = new MemoryStream();
        await audio.CopyToAsync(buffer, cts.Token);
        var file = new ByteArrayContent(buffer.ToArray());
        file.Headers.ContentType = new MediaTypeHeaderValue("application/octet-stream");
        form.Add(file, "file", fileName);
        form.Add(new StringContent(_o.Model), "model");
        form.Add(new StringContent("json"), "response_format");
        if (language is not null) form.Add(new StringContent(language), "language");
        if (prompt is not null) form.Add(new StringContent(prompt), "prompt");
        using var req = new HttpRequestMessage(HttpMethod.Post, $"{_o.Endpoint!.TrimEnd('/')}/v1/audio/transcriptions") { Content = form };
        if (!string.IsNullOrEmpty(_o.ApiKey)) req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _o.ApiKey);
        using var res = await http.SendAsync(req, cts.Token);
        if (!res.IsSuccessStatusCode) throw new HttpRequestException($"Transcription server answered {(int)res.StatusCode}.");
        using var doc = await JsonDocument.ParseAsync(await res.Content.ReadAsStreamAsync(cts.Token), cancellationToken: cts.Token);
        return doc.RootElement.TryGetProperty("text", out var t) ? t.GetString() ?? "" : "";
    }
}

public sealed class VoiceStorageOptions
{
    public string StoragePath { get; set; } = "data/voice";
}

/// <summary>Files under {root}/{userId}/{id}{ext}. Written to a temp name, then moved, so a cut-off upload leaves nothing.</summary>
public class DiskFileStore(string root)
{
    private readonly string _root = Path.GetFullPath(root);

    public async Task<string> SaveAsync(Guid userId, Guid id, string extension, Stream data, CancellationToken ct)
    {
        var rel = Path.Combine(userId.ToString("N"), id.ToString("N") + extension);
        var full = Path.Combine(_root, rel);
        Directory.CreateDirectory(Path.GetDirectoryName(full)!);
        var tmp = full + ".part";
        await using (var f = File.Create(tmp)) await data.CopyToAsync(f, ct);
        File.Move(tmp, full, overwrite: true);
        return rel;
    }

    public Stream? OpenRead(string relativePath)
    {
        var full = Path.GetFullPath(Path.Combine(_root, relativePath));
        if (!full.StartsWith(_root + Path.DirectorySeparatorChar, StringComparison.Ordinal) || !File.Exists(full)) return null;
        return File.OpenRead(full);
    }

    public void DeleteUserFiles(Guid userId)
    {
        var dir = Path.Combine(_root, userId.ToString("N"));
        if (Directory.Exists(dir)) Directory.Delete(dir, recursive: true);
    }
}

public sealed class FileVoiceStorage(IOptions<VoiceStorageOptions> options) : DiskFileStore(options.Value.StoragePath), IVoiceStorage;

public sealed class PodStorageOptions
{
    public string StoragePath { get; set; } = "data/pod";
}

public sealed class FilePodStorage(IOptions<PodStorageOptions> options) : DiskFileStore(options.Value.StoragePath), RouteOptimizer.Application.Delivery.IPodStorage;
