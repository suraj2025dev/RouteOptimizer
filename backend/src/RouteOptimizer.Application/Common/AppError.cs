namespace RouteOptimizer.Application.Common;

/// <summary>An expected failure with a stable machine code (the app switches on it) and a readable message.</summary>
public sealed class AppError(string code, string message, int status = 400) : Exception(message)
{
    public string Code { get; } = code;
    public int Status { get; } = status;

    public static AppError Validation(string message) => new("validation", message, 400);
    public static AppError NotFound(string message) => new("not_found", message, 404);
    public static AppError Unauthorized(string code, string message) => new(code, message, 401);
    public static AppError Conflict(string code, string message) => new(code, message, 409);
}
