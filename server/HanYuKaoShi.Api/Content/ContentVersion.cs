namespace HanYuKaoShi.Api.Content;

public sealed record ContentVersion(Guid Id, string Code, string Description, int SchemaVersion,
    DateTime PublishedAt, long PackageBytes, long MediaBytes, string Sha256,
    int WordCount, int CharacterCount, int LessonCount, int TaskCount, int TestCount);

public sealed record ContentFile(Guid Id, string Path, string Kind, string MimeType, long Bytes,
    string Sha256, string SourceUrl, string License, string Attribution);

public sealed record ContentIdentity(string Kind, Guid Id, Guid? StudyItemId, string StableKey);

public sealed record ContentManifest(ContentVersion Version, IReadOnlyList<ContentFile> Files,
    IReadOnlyList<ContentIdentity> Identities);

public sealed class ContentVersionRow
{
    public Guid Id { get; set; }
    public string Code { get; set; } = "";
    public string Description { get; set; } = "";
    public int SchemaVersion { get; set; }
    public DateTime PublishedAt { get; set; }
    public long PackageBytes { get; set; }
    public long MediaBytes { get; set; }
    public string Sha256 { get; set; } = "";
    public int WordCount { get; set; }
    public int CharacterCount { get; set; }
    public int LessonCount { get; set; }
    public int TaskCount { get; set; }
    public int TestCount { get; set; }

    public ContentVersion ToVersion() => new(Id, Code, Description, SchemaVersion, PublishedAt,
        PackageBytes, MediaBytes, Sha256, WordCount, CharacterCount, LessonCount, TaskCount, TestCount);
}

public sealed class ContentPayloadRow
{
    public string Payload { get; set; } = "";
}

public sealed class ContentPackageRow
{
    public Guid Id { get; set; }
    public string Payload { get; set; } = "";
    public string Sha256 { get; set; } = "";
}
