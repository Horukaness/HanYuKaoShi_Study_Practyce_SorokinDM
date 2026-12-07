using HanYuKaoShi.Api.Http;

namespace HanYuKaoShi.Api.Accounts;

public static class AccountEndpoints
{
    public static void MapAccountEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/auth").RequireRateLimiting("authentication");
        group.MapPost("/register", Register);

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
            : Results.Json(saved, statusCode: StatusCodes.Status201Created);
    }

}
