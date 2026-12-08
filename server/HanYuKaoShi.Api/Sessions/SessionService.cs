using System.Security.Cryptography;
using System.Text;
using HanYuKaoShi.Api.Accounts;
using HanYuKaoShi.Api.Storage;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace HanYuKaoShi.Api.Sessions;

public sealed record TokenPair(string TokenType, string AccessToken, string RefreshToken,
    int ExpiresIn, DateTime AccessExpiresAt, DateTime RefreshExpiresAt);

public sealed class SessionService(ApiDbContext database, IOptions<AuthSessionOptions> options, TimeProvider clock)
{
    private readonly AuthSessionOptions _options = options.Value;

    public async Task<TokenPair?> Create(Guid userId, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(userId, cancellationToken);
        if (!await database.Users.AnyAsync(x => x.Id == userId && x.Status == "active", cancellationToken))
            return null;

        var now = clock.GetUtcNow().UtcDateTime;
        var session = new AuthSession
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            CreatedAt = now,
            ExpiresAt = now.AddDays(_options.LifetimeDays)
        };
        database.Sessions.Add(session);
        var pair = Issue(session, now);
        await database.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return pair;
    }

    public async Task<TokenPair?> Refresh(string rawToken, CancellationToken cancellationToken)
    {
        if (!IsToken(rawToken, 64)) return null;
        await using var transaction = await database.BeginApiTransaction(null, cancellationToken);
        var hash = Hash(rawToken);
        var original = await database.RefreshTokens.AsNoTracking()
            .SingleOrDefaultAsync(x => x.TokenHash == hash, cancellationToken);
        if (original is null) return null;

        var session = await LockSession(original.SessionId, cancellationToken);
        var now = clock.GetUtcNow().UtcDateTime;
        if (session is null || session.RevokedAt is not null || session.ExpiresAt <= now) return null;
        var token = await database.RefreshTokens.SingleAsync(x => x.Id == original.Id, cancellationToken);
        await SetActor(session.UserId, cancellationToken);
        var active = await database.Users.AnyAsync(
            x => x.Id == session.UserId && x.Status == "active", cancellationToken);
        if (token.UsedAt is not null || !active)
        {
            session.RevokedAt = now;
            await database.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            return null;
        }

        token.UsedAt = now;
        var pair = Issue(session, now);
        await database.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return pair;
    }

    public async Task Revoke(string rawToken, CancellationToken cancellationToken)
    {
        if (!IsToken(rawToken, 64)) return;
        await using var transaction = await database.BeginApiTransaction(null, cancellationToken);
        var hash = Hash(rawToken);
        var token = await database.RefreshTokens.AsNoTracking()
            .SingleOrDefaultAsync(x => x.TokenHash == hash, cancellationToken);
        if (token is null) return;
        var session = await LockSession(token.SessionId, cancellationToken);
        if (session is not null && session.RevokedAt is null)
        {
            session.RevokedAt = clock.GetUtcNow().UtcDateTime;
            await database.SaveChangesAsync(cancellationToken);
        }
        await transaction.CommitAsync(cancellationToken);
    }

    public async Task<AppUser?> Authenticate(string rawToken, CancellationToken cancellationToken)
    {
        if (!IsToken(rawToken, 43)) return null;
        await using var transaction = await database.BeginApiTransaction(null, cancellationToken);
        var now = clock.GetUtcNow().UtcDateTime;
        var hash = Hash(rawToken);
        var session = await database.Sessions.AsNoTracking().SingleOrDefaultAsync(
            x => x.AccessTokenHash == hash && x.RevokedAt == null &&
                x.AccessExpiresAt > now && x.ExpiresAt > now, cancellationToken);
        if (session is null) return null;
        await SetActor(session.UserId, cancellationToken);
        var user = await database.Users.AsNoTracking().SingleOrDefaultAsync(
            x => x.Id == session.UserId && x.Status == "active", cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return user;
    }

    private Task<AuthSession?> LockSession(Guid id, CancellationToken cancellationToken) =>
        database.Sessions.FromSqlInterpolated($"SELECT * FROM api.auth_session WHERE id = {id} FOR UPDATE")
            .SingleOrDefaultAsync(cancellationToken);

    private Task<int> SetActor(Guid userId, CancellationToken cancellationToken) =>
        database.Database.ExecuteSqlInterpolatedAsync(
            $"SELECT set_config('hanyu.user_id', {userId.ToString()}, true)", cancellationToken);

    private TokenPair Issue(AuthSession session, DateTime now)
    {
        var accessToken = WebEncoders.Base64UrlEncode(RandomNumberGenerator.GetBytes(32));
        var refreshToken = WebEncoders.Base64UrlEncode(RandomNumberGenerator.GetBytes(48));
        session.AccessTokenHash = Hash(accessToken);
        session.AccessExpiresAt = new[] { now.AddMinutes(_options.AccessMinutes), session.ExpiresAt }.Min();
        database.RefreshTokens.Add(new RefreshToken
        {
            Id = Guid.NewGuid(),
            SessionId = session.Id,
            TokenHash = Hash(refreshToken),
            CreatedAt = now
        });
        return new TokenPair("Bearer", accessToken, refreshToken,
            (int)(session.AccessExpiresAt - now).TotalSeconds, session.AccessExpiresAt, session.ExpiresAt);
    }

    private static string Hash(string token) => Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(token)));

    private static bool IsToken(string token, int length) => token.Length == length &&
        token.All(character => char.IsAsciiLetterOrDigit(character) || character is '-' or '_');
}
