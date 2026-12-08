using System.Security.Claims;
using HanYuKaoShi.Api.Storage;
using Microsoft.EntityFrameworkCore;

namespace HanYuKaoShi.Api.Accounts;

public static class ProfileEndpoints
{
    public static void MapProfileEndpoints(this WebApplication app)
    {
        app.MapGet("/api/profile", async (ClaimsPrincipal principal, AccountRepository accounts,
            CancellationToken cancellationToken) =>
        {
            var userId = Guid.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!);
            var profile = await accounts.Profile(userId, cancellationToken);
            return profile is null ? Results.Unauthorized() : Results.Ok(profile);
        }).RequireAuthorization();

        app.MapGet("/api/admin/content-versions", async (ClaimsPrincipal principal, ApiDbContext database,
            CancellationToken cancellationToken) =>
        {
            var userId = Guid.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!);
            await using var transaction = await database.BeginApiTransaction(userId, cancellationToken, contentAdmin: true);
            var versions = await database.Database.SqlQuery<ContentVersionSummary>($"""
                SELECT id AS "Id", code AS "Code", status AS "Status", created_at AS "CreatedAt"
                FROM hanyu.content_version ORDER BY created_at DESC, id LIMIT 100
                """).ToListAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            return Results.Ok(versions);
        }).RequireAuthorization("ContentAdmin");
    }
}

public sealed record ContentVersionSummary(Guid Id, string Code, string Status, DateTime CreatedAt);
