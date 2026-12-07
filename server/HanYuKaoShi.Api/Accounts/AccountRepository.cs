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

}
