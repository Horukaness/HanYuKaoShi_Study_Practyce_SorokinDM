using System.ComponentModel.DataAnnotations;

namespace HanYuKaoShi.Api.Accounts;

public sealed record RegisterRequest(
    [property: Required(ErrorMessage = "Укажите почту."),
        EmailAddress(ErrorMessage = "Укажите корректный адрес почты."),
        MaxLength(254, ErrorMessage = "Адрес почты слишком длинный.")] string Email,
    [property: Required(ErrorMessage = "Укажите пароль."),
        StringLength(128, MinimumLength = 12, ErrorMessage = "Пароль должен содержать от 12 до 128 символов.")] string Password,
    [property: Required(ErrorMessage = "Укажите имя."),
        StringLength(100, MinimumLength = 1, ErrorMessage = "Имя должно содержать от 1 до 100 символов.")] string DisplayName);

public sealed record LoginRequest(
    [property: Required(ErrorMessage = "Укажите почту."),
        EmailAddress(ErrorMessage = "Укажите корректный адрес почты."),
        MaxLength(254, ErrorMessage = "Адрес почты слишком длинный.")] string Email,
    [property: Required(ErrorMessage = "Укажите пароль."),
        StringLength(128, MinimumLength = 1, ErrorMessage = "Недопустимая длина пароля.")] string Password);

public sealed record RefreshRequest(
    [property: Required(ErrorMessage = "Укажите токен продления."),
        StringLength(64, MinimumLength = 64, ErrorMessage = "Неверный формат токена продления.")] string RefreshToken);

public sealed record UserProfile(Guid Id, string Email, string DisplayName, string Role, DateTime CreatedAt)
{
    public static UserProfile From(AppUser user) =>
        new(user.Id, user.Email, user.DisplayName, user.RoleCode, user.CreatedAt);
}
