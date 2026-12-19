using System.Text.Json;
using System.Text.Json.Serialization;

namespace HanYuKaoShi.Api.Progress;

public sealed record ProgressAnswer(Guid TaskId, Guid? OptionId, string? Text, bool Skipped);
public sealed record ProgressRequest(Guid EventId, Guid DeviceId, Guid SourceId, Guid VersionId,
    string Kind, Guid? LessonId, Guid? TestId, string? Section,
    DateTimeOffset StartedAt, DateTimeOffset CompletedAt, List<ProgressAnswer> Answers, JsonElement Snapshot,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] Guid? ReviewSourceId = null);
public sealed class ProgressReceipt
{
    public Guid EventId { get; set; }
    public string Fingerprint { get; set; } = "";
    public string Result { get; set; } = "";
}
public sealed class JsonPayload
{
    public string Payload { get; set; } = "";
}
public sealed class ProgressHistoryRow
{
    public long Sequence { get; set; }
    public Guid EventId { get; set; }
    public string Payload { get; set; } = "";
    public string Result { get; set; } = "";
}
