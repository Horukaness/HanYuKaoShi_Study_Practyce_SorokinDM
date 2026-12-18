using System.Security.Claims;
using System.Text.Json;
using Npgsql;

namespace HanYuKaoShi.Api.Content;

public static class ContentAdminEndpoints
{
    public static void MapContentAdminEndpoints(this WebApplication app)
    {
        var group = app.MapGroup("/api/admin/content").RequireAuthorization("ContentAdmin");
        group.AddEndpointFilter(async (context, next) =>
        {
            try { return await next(context); }
            catch (ArgumentException) { return Results.Problem(statusCode: 422, title: "Проверьте поля материала, состояние версии и наличие медиафайлов."); }
            catch (JsonException) { return Results.Problem(statusCode: 422, title: "Неверный формат учебного файла."); }
            catch (PostgresException exception) when (exception.SqlState.StartsWith("23", StringComparison.Ordinal) || exception.SqlState.StartsWith("22", StringComparison.Ordinal) || exception.SqlState is "42501" or "P0002")
            { return Results.Problem(statusCode: 422, title: "Материал не соответствует структуре каталога. Опубликованные версии изменять нельзя."); }
        });
        Guid Actor(ClaimsPrincipal principal) => Guid.Parse(principal.FindFirstValue(ClaimTypes.NameIdentifier)!);
        group.MapGet("", async (ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
            Results.Ok(new { versions = JsonSerializer.Deserialize<JsonElement>(await repository.Versions(Actor(principal), cancellationToken)) }));
        group.MapPost("", async (VersionDraft draft, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
            Results.Ok(new { id = await repository.Create(Actor(principal), draft, cancellationToken) }));
        group.MapPost("/{version:guid}/upload", async (Guid version, MediaUpload upload, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
            Results.Ok(await repository.Upload(Actor(principal), version, upload, cancellationToken)));
        group.MapPost("/{version:guid}/word", async (Guid version, WordEdit edit, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
            Results.Ok(new { id = await repository.SaveWord(Actor(principal), version, edit, cancellationToken) }));
        group.MapGet("/{version:guid}/{collection}", async (Guid version, string collection, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
            Results.Ok(new { records = JsonSerializer.Deserialize<JsonElement>(await repository.Records(Actor(principal), version, collection, cancellationToken)) }));
        group.MapPut("/{version:guid}/{collection}", async (Guid version, string collection, JsonElement record, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
            Results.Ok(await repository.Save(Actor(principal), version, collection, record, cancellationToken)));
        group.MapPost("/{version:guid}/{collection}/delete", async (Guid version, string collection, JsonElement keys, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
        {
            await repository.Delete(Actor(principal), version, collection, keys, cancellationToken); return Results.NoContent();
        });
        group.MapDelete("/{version:guid}", async (Guid version, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
        {
            await repository.DeleteVersion(Actor(principal), version, cancellationToken); return Results.NoContent();
        });
        group.MapPost("/{version:guid}/archive", async (Guid version, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
        {
            await repository.Archive(Actor(principal), version, cancellationToken); return Results.NoContent();
        });
        group.MapPost("/{version:guid}/validate", async (Guid version, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
            Results.Ok(new { valid = true, sha256 = await repository.Publish(Actor(principal), version, true, cancellationToken) }));
        group.MapPost("/{version:guid}/publish", async (Guid version, ClaimsPrincipal principal, ContentAdminRepository repository, CancellationToken cancellationToken) =>
            Results.Ok(new { published = true, sha256 = await repository.Publish(Actor(principal), version, false, cancellationToken) }));
    }
}
