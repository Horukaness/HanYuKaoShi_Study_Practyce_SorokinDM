using HanYuKaoShi.Api.Http;
using HanYuKaoShi.Api.Sessions;

namespace HanYuKaoShi.Api.Accounts;

public static class AccountEndpoints
{
    public static void MapAccountEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/auth").RequireRateLimiting("authentication");
        group.MapPost("/register", Register);
        group.MapPost("/login", Login);
        group.MapPost("/refresh", Refresh);
        group.MapPost("/logout", Logout);
    }

    private static async Task<IResult> Register(RegisterRequest request, AccountRepository accounts,
        PasswordService passwords, CancellationToken cancellationToken)
    {
        if (RequestValidation.Validate(request) is { } invalid) return invalid;
        var user = new AppUser
        {
            Id = Guid.NewGuid(),
            Email = request.Email.Trim().ToLowerInvariant(),
            DisplayName = request.DisplayName.Trim()
        };
        var saved = await accounts.Register(user, passwords.Hash(user, request.Password), cancellationToken);
        return saved is null
            ? Results.Problem(statusCode: 409, title: "Не удалось создать учётную запись с указанными данными.")
            : Results.Created("/api/profile", saved);
    }

    private static async Task<IResult> Login(LoginRequest request, AccountRepository accounts,
        PasswordService passwords, SessionService sessions, CancellationToken cancellationToken)
    {
        if (RequestValidation.Validate(request) is { } invalid) return invalid;
        var record = await accounts.FindAuthentication(request.Email.Trim().ToLowerInvariant(), cancellationToken);
        var correct = passwords.Verify(record?.PasswordHash, request.Password);
        if (!correct || record?.Status != "active") return InvalidCredentials();
        var pair = await sessions.Create(record.Id, cancellationToken);
        return pair is null ? InvalidCredentials() : Results.Ok(pair);
    }

    private static async Task<IResult> Refresh(RefreshRequest request, SessionService sessions,
        CancellationToken cancellationToken)
    {
        if (RequestValidation.Validate(request) is { } invalid) return invalid;
        var pair = await sessions.Refresh(request.RefreshToken, cancellationToken);
        return pair is null
            ? Results.Problem(statusCode: 401, title: "Сеанс недействителен. Выполните вход повторно.")
            : Results.Ok(pair);
    }

    private static async Task<IResult> Logout(RefreshRequest request, SessionService sessions,
        CancellationToken cancellationToken)
    {
        if (RequestValidation.Validate(request) is { } invalid) return invalid;
        await sessions.Revoke(request.RefreshToken, cancellationToken);
        return Results.NoContent();
    }

    private static IResult InvalidCredentials() =>
        Results.Problem(statusCode: 401, title: "Неверная почта или пароль.");
}
