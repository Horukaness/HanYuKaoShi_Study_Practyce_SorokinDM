using HanYuKaoShi.Api.Storage;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace HanYuKaoShi.Api.Accounts;

public sealed class AccountRepository(ApiDbContext database)
{
    public async Task<UserProfile?> Register(AppUser user, string passwordHash, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(user.Id, cancellationToken);
        try
        {
            await database.Database.SqlQuery<Guid>(
                $"SELECT hanyu.register_user({user.Id}, {user.Email}, {passwordHash}, {user.DisplayName}) AS \"Value\"")
                .SingleAsync(cancellationToken);
            var saved = await database.Users.AsNoTracking().SingleAsync(x => x.Id == user.Id, cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            return UserProfile.From(saved);
        }
        catch (PostgresException exception) when (exception.SqlState == PostgresErrorCodes.UniqueViolation)
        {
            return null;
        }
    }

    public async Task<AuthenticationRecord?> FindAuthentication(string email, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(null, cancellationToken);
        var record = await database.Database.SqlQuery<AuthenticationRecord>(
            $"SELECT id AS \"Id\", password_hash AS \"PasswordHash\", status AS \"Status\" FROM hanyu.authentication_record({email})")
            .SingleOrDefaultAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return record;
    }

    public async Task<UserProfile?> Profile(Guid userId, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(userId, cancellationToken);
        var user = await database.Users.AsNoTracking()
            .SingleOrDefaultAsync(x => x.Id == userId && x.Status == "active", cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return user is null ? null : UserProfile.From(user);
    }
}

public sealed class AuthenticationRecord
{
    public Guid Id { get; set; }
    public string PasswordHash { get; set; } = "";
    public string Status { get; set; } = "";
}
