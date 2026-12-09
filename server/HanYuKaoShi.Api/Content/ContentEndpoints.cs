using System.Security.Claims;

namespace HanYuKaoShi.Api.Content;

public static class ContentEndpoints
{
    public static void MapContentEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/content/versions");
        group.MapGet("", async (ClaimsPrincipal principal, ContentRepository repository,
            CancellationToken cancellationToken, int offset = 0, int limit = 20) =>
        {
            if (offset < 0 || limit is < 1 or > 100)
                return Results.Problem(statusCode: 400, title: "Недопустимые параметры списка версий.");
            var versions = await repository.Published(Actor(principal), offset, limit, cancellationToken);
            return Results.Ok(new { versions });
        });
        group.MapGet("/{id:guid}/manifest", async (Guid id, ClaimsPrincipal principal,
            ContentRepository repository, CancellationToken cancellationToken) =>
        {
            var manifest = await repository.Manifest(id, Actor(principal), cancellationToken);
            return manifest is null
                ? Results.Problem(statusCode: 404, title: "Версия материалов недоступна.")
                : Results.Ok(manifest);
        });
    }

    private static Guid? Actor(ClaimsPrincipal principal) =>
        Guid.TryParse(principal.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ? id : null;
}
