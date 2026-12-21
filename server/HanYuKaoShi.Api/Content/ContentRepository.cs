using System.Text.Json;
using HanYuKaoShi.Api.Storage;
using Microsoft.EntityFrameworkCore;

namespace HanYuKaoShi.Api.Content;

public sealed class ContentRepository(ApiDbContext database)
{
    private const string VersionColumns = """
        SELECT v.id AS "Id", v.code AS "Code", v.description AS "Description",
            v.package_schema::integer AS "SchemaVersion", v.published_at AS "PublishedAt",
            octet_length(convert_to(v.frozen_payload::text, 'UTF8'))::bigint AS "PackageBytes",
            coalesce((SELECT sum((m->>'byte_size')::bigint)
                FROM jsonb_array_elements(v.frozen_payload->'media') m), 0)::bigint AS "MediaBytes",
            v.manifest_sha256 AS "Sha256",
            (SELECT count(*)::integer FROM jsonb_array_elements(v.frozen_payload->'words') word
                WHERE NOT coalesce((word->>'is_supplemental')::boolean,false)) AS "WordCount",
            jsonb_array_length(v.frozen_payload->'characters') AS "CharacterCount",
            jsonb_array_length(v.frozen_payload->'lessons') AS "LessonCount",
            jsonb_array_length(v.frozen_payload->'tasks') AS "TaskCount",
            jsonb_array_length(v.frozen_payload->'tests') AS "TestCount"
        FROM hanyu.content_version v
        """;

    public async Task<IReadOnlyList<ContentVersion>> Published(Guid? actor, int offset, int limit,
        CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(actor, cancellationToken);
        var rows = await database.Database.SqlQueryRaw<ContentVersionRow>(VersionColumns + """

            WHERE v.status = 'published'
            ORDER BY v.published_at DESC, v.id DESC OFFSET {0} LIMIT {1}
            """, offset, limit).ToListAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return rows.Select(row => row.ToVersion()).ToList();
    }

    public async Task<ContentManifest?> Manifest(Guid versionId, Guid? actor, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(actor, cancellationToken);
        var row = await database.Database.SqlQueryRaw<ContentVersionRow>(VersionColumns + """

            WHERE v.id = {0} AND v.status IN ('published', 'archived')
            """, versionId).SingleOrDefaultAsync(cancellationToken);
        if (row is null) return null;
        var stored = await database.Database.SqlQuery<ContentPayloadRow>($"""
            SELECT frozen_payload::text AS "Payload" FROM hanyu.content_version
            WHERE id = {versionId} AND status IN ('published', 'archived')
            """).SingleOrDefaultAsync(cancellationToken);
        if (stored is null) return null;
        using var document = JsonDocument.Parse(stored.Payload);
        var payload = document.RootElement;
        var files = payload.GetProperty("media").EnumerateArray().Select(file => new ContentFile(
            file.GetProperty("id").GetGuid(), file.GetProperty("relative_path").GetString()!,
            file.GetProperty("kind").GetString()!, file.GetProperty("mime_type").GetString()!,
            file.GetProperty("byte_size").GetInt64(), file.GetProperty("sha256").GetString()!,
            file.GetProperty("source_url").GetString()!, file.GetProperty("license").GetString()!,
            file.GetProperty("attribution").GetString()!)).ToList();
        var items = payload.GetProperty("studyItems").EnumerateArray().ToDictionary(
            item => item.GetProperty("id").GetGuid(), item => item.GetProperty("stable_key").GetString()!);
        var identities = new List<ContentIdentity>();
        foreach (var (collection, kind) in new[] { ("words", "word"), ("characters", "character") })
        {
            foreach (var entry in payload.GetProperty(collection).EnumerateArray())
            {
                var itemId = entry.GetProperty("item_id").GetGuid();
                identities.Add(new ContentIdentity(kind, entry.GetProperty("id").GetGuid(), itemId, items[itemId]));
            }
        }
        foreach (var (collection, kind) in new[] { ("lessons", "lesson"), ("tasks", "task"), ("tests", "test") })
        {
            foreach (var entry in payload.GetProperty(collection).EnumerateArray())
                identities.Add(new ContentIdentity(kind, entry.GetProperty("id").GetGuid(), null,
                    entry.GetProperty("stable_key").GetString()!));
        }
        await transaction.CommitAsync(cancellationToken);
        return new ContentManifest(row.ToVersion(), files, identities);
    }

    public async Task<ContentFile?> File(Guid versionId, Guid fileId, Guid? actor,
        CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(actor, cancellationToken);
        var file = await database.Database.SqlQuery<ContentFile>($"""
            SELECT m.id AS "Id", m.relative_path AS "Path", m.kind AS "Kind",
                m.mime_type AS "MimeType", m.byte_size AS "Bytes", m.sha256 AS "Sha256",
                m.source_url AS "SourceUrl", m.license AS "License", m.attribution AS "Attribution"
            FROM hanyu.content_version v CROSS JOIN LATERAL jsonb_to_recordset(v.frozen_payload->'media')
                AS m(id uuid,relative_path text,kind text,mime_type text,byte_size bigint,
                    sha256 text,source_url text,license text,attribution text)
            WHERE v.id={versionId} AND v.status IN ('published','archived') AND m.id={fileId}
            """).SingleOrDefaultAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return file;
    }

    public async Task<ContentPackageRow?> Package(Guid versionId, Guid? actor, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(actor, cancellationToken);
        var package = await database.Database.SqlQuery<ContentPackageRow>($"""
            SELECT id AS "Id", frozen_payload::text AS "Payload", manifest_sha256 AS "Sha256"
            FROM hanyu.content_version WHERE id = {versionId} AND status IN ('published', 'archived')
            """).SingleOrDefaultAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return package;
    }
}
