namespace RouteOptimizer.Application.Sync;

using System.Text.Json;

/// <summary>One change made on a phone. <see cref="Fields"/> holds only the fields that changed (a patch).</summary>
public sealed record MutationDto(Guid Id, string Entity, string Op, Guid EntityId, Dictionary<string, JsonElement>? Fields);

public sealed record PushRequest(List<MutationDto> Mutations);

public sealed record MutationResult(Guid Id, string Status, string? Error = null, string? Message = null, long? Version = null);

public sealed record PushResponse(List<MutationResult> Results, long ServerVersion);

public sealed record PullResponse(
    List<Dictionary<string, object?>> StopTypes,
    List<Dictionary<string, object?>> Routes,
    List<Dictionary<string, object?>> Stops,
    List<Dictionary<string, object?>> ImportTemplates,
    List<Dictionary<string, object?>> VoiceClips,
    long Cursor,
    bool HasMore);

public static class SyncEntities
{
    public const string StopType = "stop_type";
    public const string Route = "route";
    public const string Stop = "stop";
    public const string ImportTemplate = "import_template";
    public const string VoiceClip = "voice_clip";
}

public static class MutationStatuses
{
    public const string Applied = "applied";
    public const string Rejected = "rejected";
}

/// <summary>A field value the server will not accept. The whole mutation is rejected and nothing of it is applied.</summary>
public sealed class FieldError(string code, string message) : Exception(message)
{
    public string Code { get; } = code;
}

public static class VoiceLimits
{
    public const int MaxDurationMs = 10 * 60 * 1000;
    public const long MaxBytes = 15 * 1024 * 1024;
    public const int MaxTranscript = 20_000;
    public const int MaxClipsPerRoute = 500;
}
