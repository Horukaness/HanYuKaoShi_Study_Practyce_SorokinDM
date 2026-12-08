using Microsoft.AspNetCore.Identity;

namespace HanYuKaoShi.Api.Accounts;

public sealed class PasswordService
{
    private readonly PasswordHasher<AppUser> _hasher = new();
    private readonly string _dummyHash;

    public PasswordService()
    {
        _dummyHash = _hasher.HashPassword(new AppUser(), Guid.NewGuid().ToString());
    }

    public string Hash(AppUser user, string password) => _hasher.HashPassword(user, password);

    public bool Verify(string? hash, string password)
    {
        try
        {
            var result = _hasher.VerifyHashedPassword(new AppUser(), hash ?? _dummyHash, password);
            return hash is not null && result != PasswordVerificationResult.Failed;
        }
        catch (FormatException)
        {
            return false;
        }
    }
}
