using Microsoft.AspNetCore.Identity;

namespace HanYuKaoShi.Api.Accounts;

public sealed class PasswordService
{
    private readonly PasswordHasher<AppUser> _hasher = new();

    public string Hash(AppUser user, string password) => _hasher.HashPassword(user, password);
}
