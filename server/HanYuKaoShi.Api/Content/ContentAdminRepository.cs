using System.Text.Json;
using HanYuKaoShi.Api.Progress;
using HanYuKaoShi.Api.Storage;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace HanYuKaoShi.Api.Content;

public sealed record VersionDraft(string Code, string Description);
public sealed record WordEdit(Guid? Id, string Hanzi, string Pinyin, string Translation, int Level);
public sealed record MediaUpload(string Kind, string MimeType, string SourceUrl, string License, string Attribution, byte[] Data);
public sealed class ColumnDescription
{
    public string Name { get; set; } = "";
}
public sealed class ContentAdminRepository(ApiDbContext database, ContentFileStore files)
{
    private static readonly IReadOnlyDictionary<string, (string Table, string[] Keys)> Collections =
        new Dictionary<string, (string, string[])>
        {
            ["words"] = ("word", ["id"]),
            ["characters"] = ("character", ["id"]),
            ["lessons"] = ("lesson", ["id"]),
            ["tasks"] = ("task", ["id"]),
            ["tests"] = ("test_definition", ["id"]),
            ["media"] = ("media_asset", ["id"]),
            ["studyItems"] = ("study_item", ["id"]),
            ["wordExamples"] = ("word_example", ["id"]),
            ["options"] = ("task_option", ["id"]),
            ["tokens"] = ("task_token", ["id"]),
            ["acceptedAnswers"] = ("task_accepted_answer", ["task_id", "text_value"]),
            ["lessonWords"] = ("lesson_word", ["lesson_id", "word_id"]),
            ["lessonTasks"] = ("lesson_task", ["lesson_id", "task_id"]),
            ["sections"] = ("test_section", ["id"]),
            ["testTasks"] = ("test_task", ["section_id", "task_id"]),
            ["wordCategories"] = ("word_category", ["code"]),
            ["wordCategoryLinks"] = ("word_category_link", ["word_id", "category_code"]),
            ["wordCharacters"] = ("word_character", ["word_id", "position"]),
            ["wordMedia"] = ("word_media", ["word_id", "media_asset_id"]),
            ["taskMedia"] = ("task_media", ["task_id", "media_asset_id"])
        };

    public async Task<string> Versions(Guid user, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        var row = await database.Database.SqlQuery<JsonPayload>($"""
            SELECT coalesce(jsonb_agg(to_jsonb(v) - 'frozen_payload' ORDER BY created_at DESC),'[]')::text AS "Payload" FROM hanyu.content_version v
            """).SingleAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken); return row.Payload;
    }
    public async Task<Guid> Create(Guid user, VersionDraft draft, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(draft.Code) || draft.Code.Length > 100 || draft.Description.Length > 4000) throw new ArgumentException("Invalid version");
        var id = Guid.NewGuid();
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        await database.Database.ExecuteSqlInterpolatedAsync($"INSERT INTO hanyu.content_version(id,code,description,created_by,package_schema) VALUES({id},{draft.Code.Trim()},{draft.Description},{user},2)", cancellationToken);
        await transaction.CommitAsync(cancellationToken); return id;
    }
    private async Task Draft(Guid version, CancellationToken cancellationToken)
    {
        var count = await database.Database.SqlQuery<int>($"SELECT count(*)::integer AS \"Value\" FROM hanyu.content_version WHERE id={version} AND status='draft'").SingleAsync(cancellationToken);
        if (count != 1) throw new ArgumentException("Only a draft can be changed");
        await database.Database.ExecuteSqlInterpolatedAsync($"SELECT 1 FROM hanyu.content_version WHERE id={version} FOR UPDATE", cancellationToken);
    }
    public async Task<ContentFile> Upload(Guid user, Guid version, MediaUpload upload, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        await Draft(version, cancellationToken);
        var file = await files.Save(version, upload, cancellationToken);
        await database.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO hanyu.media_asset(id,content_version_id,relative_path,kind,mime_type,sha256,byte_size,source_url,license,attribution)
            VALUES({file.Id},{version},{file.Path},{file.Kind},{file.MimeType},{file.Sha256},{file.Bytes},{file.SourceUrl},{file.License},{file.Attribution})
            """, cancellationToken);
        await transaction.CommitAsync(cancellationToken); return file;
    }
    public async Task<Guid> SaveWord(Guid user, Guid version, WordEdit edit, CancellationToken cancellationToken)
    {
        if (edit.Level is < 1 or > 3 || string.IsNullOrWhiteSpace(edit.Hanzi) || string.IsNullOrWhiteSpace(edit.Pinyin) ||
            string.IsNullOrWhiteSpace(edit.Translation) || edit.Hanzi.Length > 100 || edit.Pinyin.Length > 300 || edit.Translation.Length > 1000) throw new ArgumentException("Invalid word");
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        await Draft(version, cancellationToken);
        var id = edit.Id ?? Guid.NewGuid();
        if (edit.Id is null)
        {
            var item = Guid.NewGuid();
            await database.Database.ExecuteSqlInterpolatedAsync($"INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES({item},{"word-" + item.ToString("N")},'word')", cancellationToken);
            await database.Database.ExecuteSqlInterpolatedAsync($"INSERT INTO hanyu.word(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation) VALUES({id},{version},{item},{edit.Level},{edit.Hanzi.Trim()},{edit.Pinyin.Trim()},{edit.Translation.Trim()})", cancellationToken);
        }
        else
        {
            var count = await database.Database.ExecuteSqlInterpolatedAsync($"UPDATE hanyu.word SET hanzi={edit.Hanzi.Trim()},pinyin={edit.Pinyin.Trim()},translation={edit.Translation.Trim()},hsk_level_id={edit.Level} WHERE id={id} AND content_version_id={version}", cancellationToken);
            if (count != 1) throw new ArgumentException("Unknown word");
        }
        await transaction.CommitAsync(cancellationToken); return id;
    }
    public async Task<string> Records(Guid user, Guid version, string collection, CancellationToken cancellationToken)
    {
        if (!Collections.TryGetValue(collection, out var definition)) throw new ArgumentException("Unknown collection");
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        var filter = definition.Table is "study_item" or "word_category" ? "TRUE" : $"hanyu.content_record_version('{definition.Table}',to_jsonb(r))=@version";
        var query = $"SELECT coalesce(jsonb_agg(to_jsonb(r)),'[]')::text AS \"Payload\" FROM hanyu.{definition.Table} r WHERE {filter}";
        var row = await database.Database.SqlQueryRaw<JsonPayload>(query, new NpgsqlParameter("version", version)).SingleAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken); return row.Payload;
    }
    public async Task<JsonElement> Save(Guid user, Guid version, string collection, JsonElement record, CancellationToken cancellationToken)
    {
        if (!Collections.TryGetValue(collection, out var definition) || record.ValueKind != JsonValueKind.Object) throw new ArgumentException("Unknown material");
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        await Draft(version, cancellationToken);
        var columns = await database.Database.SqlQuery<ColumnDescription>($"""
            SELECT column_name AS "Name" FROM information_schema.columns WHERE table_schema='hanyu' AND table_name={definition.Table}
            """).ToListAsync(cancellationToken);
        var allowed = columns.Select(c => c.Name).ToHashSet();
        var body = record.EnumerateObject().ToDictionary(p => p.Name, p => (object?)p.Value);
        if (body.Keys.Any(key => !allowed.Contains(key))) throw new ArgumentException("Unknown field");
        if (allowed.Contains("content_version_id")) body["content_version_id"] = version;
        if (definition.Keys.SequenceEqual(["id"]) && !body.ContainsKey("id")) body["id"] = Guid.NewGuid();
        if (definition.Keys.Any(key => !body.ContainsKey(key))) throw new ArgumentException("Missing key");
        var names = body.Keys.ToList();
        var quoted = string.Join(',', names.Select(key => $"\"{key}\""));
        var updates = names.Except(definition.Keys).Select(key => $"\"{key}\"=excluded.\"{key}\"").ToList();
        var conflict = definition.Table is "study_item" or "word_category" || updates.Count == 0 ? "DO NOTHING" : "DO UPDATE SET " + string.Join(',', updates);
        var sql = $"INSERT INTO hanyu.{definition.Table} ({quoted}) SELECT {quoted} FROM jsonb_populate_record(NULL::hanyu.{definition.Table},CAST(@body AS jsonb)) ON CONFLICT({string.Join(',', definition.Keys)}) {conflict}";
        await database.Database.ExecuteSqlRawAsync(sql, [new NpgsqlParameter("body", JsonSerializer.Serialize(body))], cancellationToken);
        await transaction.CommitAsync(cancellationToken); return JsonSerializer.SerializeToElement(body);
    }
    public async Task Delete(Guid user, Guid version, string collection, JsonElement keys, CancellationToken cancellationToken)
    {
        if (!Collections.TryGetValue(collection, out var definition) || keys.ValueKind != JsonValueKind.Object || definition.Keys.Any(key => !keys.TryGetProperty(key, out _))) throw new ArgumentException("Invalid key");
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        await Draft(version, cancellationToken);
        var filter = definition.Table is "study_item" or "word_category" ? "TRUE" : $"hanyu.content_record_version('{definition.Table}',to_jsonb(r))=@version";
        var predicate = string.Join(" AND ", definition.Keys.Select(key => $"r.\"{key}\"=k.\"{key}\""));
        var query = $"DELETE FROM hanyu.{definition.Table} r USING jsonb_populate_record(NULL::hanyu.{definition.Table},CAST(@keys AS jsonb)) k WHERE {filter} AND {predicate}";
        await database.Database.ExecuteSqlRawAsync(query,
            [new NpgsqlParameter("version", version), new NpgsqlParameter("keys", keys.GetRawText())], cancellationToken);
        await transaction.CommitAsync(cancellationToken);
    }
    public async Task<string> Publish(Guid user, Guid version, bool validateOnly, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        await Draft(version, cancellationToken);
        var materialCount = await database.Database.SqlQuery<int>($"""
            SELECT ((SELECT count(*) FROM hanyu.word WHERE content_version_id={version})+
              (SELECT count(*) FROM hanyu.character WHERE content_version_id={version})+
              (SELECT count(*) FROM hanyu.lesson WHERE content_version_id={version})+
              (SELECT count(*) FROM hanyu.test_definition WHERE content_version_id={version} AND is_active))::integer AS "Value"
            """).SingleAsync(cancellationToken);
        if (materialCount == 0) throw new ArgumentException("Empty version");
        var media = await database.Database.SqlQuery<ContentFile>($"""
            SELECT id AS "Id",relative_path AS "Path",kind AS "Kind",mime_type AS "MimeType",byte_size AS "Bytes",sha256 AS "Sha256",
                source_url AS "SourceUrl",license AS "License",attribution AS "Attribution" FROM hanyu.media_asset WHERE content_version_id={version}
            """).ToListAsync(cancellationToken);
        foreach (var file in media) { await using var stream = await files.Open(file, cancellationToken); if (stream is null) throw new ArgumentException("Media is missing or damaged"); }
        var hash = await database.Database.SqlQuery<string>($"SELECT hanyu.publish_content_version({version}) AS \"Value\"").SingleAsync(cancellationToken);
        if (!validateOnly) await transaction.CommitAsync(cancellationToken);
        return hash;
    }
    public async Task DeleteVersion(Guid user, Guid version, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        await database.Database.ExecuteSqlInterpolatedAsync($"SELECT hanyu.delete_draft_version({version})", cancellationToken);
        await transaction.CommitAsync(cancellationToken);
    }
    public async Task Archive(Guid user, Guid version, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken, true);
        await database.Database.ExecuteSqlInterpolatedAsync($"SELECT hanyu.archive_content_version({version})", cancellationToken);
        await transaction.CommitAsync(cancellationToken);
    }
}
