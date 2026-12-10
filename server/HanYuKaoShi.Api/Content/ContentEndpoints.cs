using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.Net.Http.Headers;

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
        group.MapGet("/{id:guid}/package", async (Guid id, ClaimsPrincipal principal,
            ContentRepository repository, CancellationToken cancellationToken) =>
        {
            var package = await repository.Package(id, Actor(principal), cancellationToken);
            if (package is null) return UnavailableVersion();
            var bytes = Encoding.UTF8.GetBytes(package.Payload);
            var hash = Convert.ToHexStringLower(SHA256.HashData(bytes));
            if (!string.Equals(hash, package.Sha256, StringComparison.Ordinal))
                return Results.Problem(statusCode: 503, title: "Не удалось подтвердить целостность учебного пакета.");
            return Results.File(bytes, "application/json", $"hanyu-{id:D}.json", enableRangeProcessing: true,
                entityTag: new EntityTagHeaderValue($"\"{hash}\""));
        });
        group.MapGet("/{id:guid}/files/{fileId:guid}", async (Guid id, Guid fileId, ClaimsPrincipal principal,
            ContentRepository repository, ContentFileStore files, CancellationToken cancellationToken) =>
        {
            var manifest = await repository.Manifest(id, Actor(principal), cancellationToken);
            if (manifest is null) return UnavailableVersion();
            var file = manifest.Files.SingleOrDefault(item => item.Id == fileId);
            if (file is null) return Results.Problem(statusCode: 404, title: "Учебный файл не найден.");
            var stream = await files.Open(file, cancellationToken);
            if (stream is null)
                return Results.Problem(statusCode: 503, title: "Учебный файл временно недоступен.");
            return Results.Stream(stream, file.MimeType, Path.GetFileName(file.Path), enableRangeProcessing: true,
                entityTag: new EntityTagHeaderValue($"\"{file.Sha256}\""));
        });
    }

    private static IResult UnavailableVersion() =>
        Results.Problem(statusCode: 404, title: "Версия материалов недоступна.");

    private static Guid? Actor(ClaimsPrincipal principal) =>
        Guid.TryParse(principal.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ? id : null;
}
