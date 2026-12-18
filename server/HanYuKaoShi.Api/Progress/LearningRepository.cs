using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using HanYuKaoShi.Api.Storage;
using Microsoft.EntityFrameworkCore;

namespace HanYuKaoShi.Api.Progress;

public sealed record LearningRequest(Guid EventId, Guid DeviceId, string Kind, Guid? ItemId, int Revision,
    string? Rating, DateTimeOffset OccurredAt, int? Level, bool Enabled, int Hour, int Minute, string TimeZone);

public sealed class LearningRepository(ApiDbContext database)
{
    public async Task<string> State(Guid user, CancellationToken cancellationToken)
    {
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken);
        var row = await database.Database.SqlQuery<JsonPayload>($"""
            SELECT (hanyu.export_user_progress({user}) - ARRAY['attempts','answers','results','sectionResults','exercises','confirmedEvents'])::text AS "Payload"
            """).SingleAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return row.Payload;
    }

    public async Task<string> Save(Guid user, LearningRequest request, CancellationToken cancellationToken)
    {
        if (request.EventId == Guid.Empty || request.DeviceId == Guid.Empty || request.Revision < 0 ||
            request.OccurredAt > DateTimeOffset.UtcNow.AddMinutes(5) || request.Kind is not ("srs_add" or "srs_review" or "settings"))
            throw new ArgumentException("Invalid learning event");
        var fingerprint = Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(JsonSerializer.Serialize(request))));
        await using var transaction = await database.BeginApiTransaction(user, cancellationToken);
        await database.Database.ExecuteSqlInterpolatedAsync($"SELECT pg_advisory_xact_lock(hashtextextended({request.EventId.ToString()},0))", cancellationToken);
        var previous = await database.Database.SqlQuery<ProgressReceipt>($"""
            SELECT event_id AS "EventId", fingerprint AS "Fingerprint", result_json::text AS "Result"
            FROM api.learning_event WHERE event_id={request.EventId} AND user_id={user}
            """).SingleOrDefaultAsync(cancellationToken);
        if (previous is not null)
        {
            if (previous.Fingerprint != fingerprint) throw new ArgumentException("Event content changed");
            await transaction.CommitAsync(cancellationToken); return previous.Result;
        }
        if (request.Kind == "settings")
        {
            if (request.Level is < 1 or > 3 || request.Hour is < 0 or > 23 || request.Minute is < 0 or > 59 ||
                string.IsNullOrWhiteSpace(request.TimeZone) || request.TimeZone.Length > 100) throw new ArgumentException("Invalid settings");
            var zone = await database.Database.SqlQuery<int>($"SELECT count(*)::integer AS \"Value\" FROM pg_timezone_names WHERE name={request.TimeZone}").SingleAsync(cancellationToken);
            if (zone != 1) throw new ArgumentException("Invalid time zone");
            await database.Database.ExecuteSqlInterpolatedAsync($"""
                SELECT hanyu.save_user_settings({request.EventId},{user},{request.DeviceId},{request.Revision},
                    CAST({request.Level} AS smallint),{request.Enabled},CAST({request.Hour} AS smallint),CAST({request.Minute} AS smallint),{request.TimeZone},{request.OccurredAt})
                """, cancellationToken);
        }
        else
        {
            if (request.ItemId is null || request.ItemId == Guid.Empty) throw new ArgumentException("Invalid study item");
            if (request.Kind == "srs_add")
                await database.Database.ExecuteSqlInterpolatedAsync($"SELECT hanyu.add_srs_item({user},{request.ItemId},{request.OccurredAt})", cancellationToken);
            else
            {
                if (request.Rating is not ("again" or "hard" or "good" or "easy")) throw new ArgumentException("Invalid rating");
                await database.Database.ExecuteSqlInterpolatedAsync($"SELECT hanyu.review_srs({request.EventId},{user},{request.DeviceId},{request.ItemId},{request.Revision},{request.Rating},{request.OccurredAt})", cancellationToken);
            }
        }
        var result = JsonSerializer.Serialize(new { eventId = request.EventId, confirmed = true, revision = request.Kind == "settings" ? request.Revision + 1 : (int?)null });
        await database.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO api.learning_event(event_id,user_id,fingerprint,result_json)
            VALUES({request.EventId},{user},{fingerprint},CAST({result} AS jsonb))
            """, cancellationToken);
        await transaction.CommitAsync(cancellationToken); return result;
    }
}
