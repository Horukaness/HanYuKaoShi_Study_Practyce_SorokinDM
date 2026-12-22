using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using HanYuKaoShi.Api.Storage;
using Microsoft.EntityFrameworkCore;

namespace HanYuKaoShi.Api.Progress;

public sealed class ProgressRepository(ApiDbContext database)
{
    public async Task<IReadOnlyList<ProgressHistoryRow>> History(Guid user, long after, int limit, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken);
        var rows = await database.Database.SqlQuery<ProgressHistoryRow>($"""
            SELECT sequence AS "Sequence",event_id AS "EventId",payload_json::text AS "Payload",result_json::text AS "Result"
            FROM api.progress_event WHERE user_id={user} AND sequence>{after} ORDER BY sequence LIMIT {limit}
            """).ToListAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken); return rows;
    }
    public async Task<string> Save(Guid user, ProgressRequest request, CancellationToken cancellationToken)
    {
        if (request.EventId == Guid.Empty || request.DeviceId == Guid.Empty || request.SourceId == Guid.Empty ||
            request.VersionId == Guid.Empty || request.Kind is not ("exercise" or "exam" or "diagnostic") ||
            request.Answers is null || request.Answers.Count is < 1 or > 100 ||
            request.Answers.Select(answer => answer.TaskId).Distinct().Count() != request.Answers.Count ||
            request.StartedAt > request.CompletedAt || request.CompletedAt > DateTimeOffset.UtcNow.AddMinutes(5) ||
            request.Snapshot.ValueKind != JsonValueKind.Object)
            throw new ArgumentException("Invalid result");
        var fingerprint = Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(JsonSerializer.Serialize(request))));
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken);
        await database.Database.ExecuteSqlInterpolatedAsync(
            $"SELECT pg_advisory_xact_lock(hashtextextended({request.EventId.ToString()}, 0))", cancellationToken);
        var previous = await database.Database.SqlQuery<ProgressReceipt>($"""
            SELECT event_id AS "EventId", fingerprint AS "Fingerprint", result_json::text AS "Result"
            FROM api.progress_event WHERE event_id={request.EventId} AND user_id={user}
            """).SingleOrDefaultAsync(cancellationToken);
        if (previous is not null)
        {
            if (previous.Fingerprint != fingerprint) throw new ArgumentException("Event content changed");
            await transaction.CommitAsync(cancellationToken);
            return previous.Result;
        }
        var stored = await database.Database.SqlQuery<JsonPayload>($"""
            SELECT api.progress_content({user},{request.VersionId})::text AS "Payload"
            """).SingleOrDefaultAsync(cancellationToken) ?? throw new ArgumentException("Unknown version");
        if (string.IsNullOrEmpty(stored.Payload)) throw new ArgumentException("Unknown version");
        using var document = JsonDocument.Parse(stored.Payload);
        var package = document.RootElement;
        var tasks = package.GetProperty("tasks").EnumerateArray().ToDictionary(item => item.GetProperty("id").GetGuid());
        var options = package.GetProperty("options").EnumerateArray().ToDictionary(item => item.GetProperty("id").GetGuid());
        if (request.ReviewSourceId is Guid reviewSource)
        {
            if (request.Kind != "exercise" || reviewSource == request.SourceId || request.Answers.Count != 1)
                throw new ArgumentException("Invalid mistake review");
            var original = await database.Database.SqlQuery<JsonPayload>($"""
                SELECT payload_json::text AS "Payload" FROM api.progress_event
                WHERE user_id={user} AND source_id={reviewSource} AND source_kind='exercise'
                """).SingleOrDefaultAsync(cancellationToken) ?? throw new ArgumentException("Unknown review source");
            var source = JsonSerializer.Deserialize<ProgressRequest>(original.Payload) ?? throw new ArgumentException("Invalid review source");
            if (source.ReviewSourceId is not null || source.VersionId != request.VersionId || source.LessonId != request.LessonId ||
                source.Answers.Count != 1 || source.Answers[0].TaskId != request.Answers[0].TaskId ||
                !tasks.TryGetValue(source.Answers[0].TaskId, out var sourceTask) || Grade(package, sourceTask, source.Answers[0]))
                throw new ArgumentException("Invalid review source");
        }
        HashSet<Guid> expected;
        if (request.Kind == "exercise")
        {
            if (request.LessonId is null || request.TestId is not null || request.Section is not null || request.Answers.Count != 1)
                throw new ArgumentException("Invalid exercise");
            expected = package.GetProperty("lessonTasks").EnumerateArray()
                .Where(item => item.GetProperty("lesson_id").GetGuid() == request.LessonId)
                .Select(item => item.GetProperty("task_id").GetGuid()).ToHashSet();
        }
        else
        {
            if (request.TestId is null || request.LessonId is not null) throw new ArgumentException("Invalid test");
            var test = package.GetProperty("tests").EnumerateArray().SingleOrDefault(item => item.GetProperty("id").GetGuid() == request.TestId);
            if (test.ValueKind == JsonValueKind.Undefined || !test.GetProperty("is_active").GetBoolean() ||
                test.GetProperty("kind").GetString() != (request.Kind == "exam" ? "mock" : "diagnostic"))
                throw new ArgumentException("Invalid test type");
            if (request.Section is not null && (request.Kind != "exam" || request.Section is not ("listening" or "reading" or "writing")))
                throw new ArgumentException("Invalid section");
            var sections = package.GetProperty("sections").EnumerateArray().Where(item => item.GetProperty("test_id").GetGuid() == request.TestId &&
                (request.Section is null || item.GetProperty("code").GetString() == request.Section)).Select(item => item.GetProperty("id").GetGuid()).ToHashSet();
            expected = package.GetProperty("testTasks").EnumerateArray().Where(item => sections.Contains(item.GetProperty("section_id").GetGuid()))
                .Select(item => item.GetProperty("task_id").GetGuid()).ToHashSet();
            if (!expected.SetEquals(request.Answers.Select(answer => answer.TaskId))) throw new ArgumentException("Incomplete test");
            if (test.TryGetProperty("duration_seconds", out var duration) && duration.ValueKind == JsonValueKind.Number &&
                request.CompletedAt - request.StartedAt > TimeSpan.FromSeconds(duration.GetInt32() + 1))
                throw new ArgumentException("Expired test");
        }
        var correct = 0;
        foreach (var answer in request.Answers)
        {
            if (!expected.Contains(answer.TaskId) || !tasks.ContainsKey(answer.TaskId) ||
                (answer.Skipped && (answer.OptionId is not null || answer.Text is not null)) ||
                (answer.OptionId is not null && (!options.TryGetValue(answer.OptionId.Value, out var option) || option.GetProperty("task_id").GetGuid() != answer.TaskId)))
                throw new ArgumentException("Invalid answer");
            if (Grade(package, tasks[answer.TaskId], answer)) correct++;
        }
        // Match Npgsql's microsecond precision before PostgreSQL parses the JSON timestamp.
        var completedAt = request.CompletedAt.AddTicks(
            -(request.CompletedAt.Ticks % TimeSpan.TicksPerMicrosecond));
        var answers = JsonSerializer.Serialize(request.Answers.Select(answer => new
        {
            taskId = answer.TaskId,
            optionId = answer.OptionId,
            text = answer.Text,
            skipped = answer.Skipped,
            answeredAt = completedAt
        }));
        if (request.Kind == "exercise")
        {
            var answer = request.Answers[0];
            await database.Database.ExecuteSqlInterpolatedAsync($"""
                SELECT hanyu.save_exercise_result({request.EventId},{user},{request.DeviceId},{request.LessonId},{answer.TaskId},
                    {answer.OptionId},{answer.Text},{answer.Skipped},{request.StartedAt},{request.CompletedAt})
                """, cancellationToken);
        }
        else if (request.Section is null)
        {
            await database.Database.ExecuteSqlInterpolatedAsync($"""
                SELECT hanyu.begin_attempt({request.SourceId},{user},{request.DeviceId},NULL::uuid,{request.TestId},{request.StartedAt})
                """, cancellationToken);
            await database.Database.ExecuteSqlInterpolatedAsync($"""
                CALL hanyu.submit_attempt({request.SourceId},{request.EventId},{request.DeviceId},CAST({answers} AS jsonb),{completedAt})
                """, cancellationToken);
        }
        var result = JsonSerializer.Serialize(new
        {
            eventId = request.EventId,
            sourceId = request.SourceId,
            confirmed = true,
            correctCount = correct,
            questionCount = request.Answers.Count
        });
        await database.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO api.progress_event(event_id,user_id,device_id,source_id,source_kind,version_id,fingerprint,payload_json,result_json)
            VALUES({request.EventId},{user},{request.DeviceId},{request.SourceId},{request.Kind},{request.VersionId},{fingerprint},
                CAST({JsonSerializer.Serialize(request)} AS jsonb),CAST({result} AS jsonb))
            """, cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return result;
    }

    private static bool Grade(JsonElement package, JsonElement task, ProgressAnswer answer)
    {
        var type = package.GetProperty("taskTypes").EnumerateArray().Single(item => item.GetProperty("code").GetString() == task.GetProperty("type_code").GetString());
        var kind = type.GetProperty("answer_kind").GetString();
        if (answer.Skipped) return false;
        if ((kind == "choice" && (answer.OptionId is null || answer.Text is not null)) ||
            (kind != "choice" && (answer.OptionId is not null || answer.Text is null))) throw new ArgumentException("Invalid answer format");
        if (kind == "choice") return package.GetProperty("options").EnumerateArray()
            .Single(option => option.GetProperty("id").GetGuid() == answer.OptionId).GetProperty("is_correct").GetBoolean();
        string Normalize(string value) => Regex.Replace(value, @"\s+", "");
        var id = task.GetProperty("id").GetGuid();
        if (kind == "sentence") return Normalize(answer.Text!) == Normalize(string.Concat(package.GetProperty("tokens").EnumerateArray()
            .Where(item => item.GetProperty("task_id").GetGuid() == id).OrderBy(item => item.GetProperty("correct_position").GetInt32())
            .Select(item => item.GetProperty("text_value").GetString())));
        return package.GetProperty("acceptedAnswers").EnumerateArray().Any(item => item.GetProperty("task_id").GetGuid() == id &&
            Normalize(item.GetProperty("text_value").GetString()!) == Normalize(answer.Text!));
    }
}
