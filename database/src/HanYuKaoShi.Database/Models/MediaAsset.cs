using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class MediaAsset
{
    public Guid Id { get; set; }

    public Guid ContentVersionId { get; set; }

    public string RelativePath { get; set; } = null!;

    public string Kind { get; set; } = null!;

    public string MimeType { get; set; } = null!;

    public string Sha256 { get; set; } = null!;

    public long ByteSize { get; set; }

    public string SourceUrl { get; set; } = null!;

    public string License { get; set; } = null!;

    public string Attribution { get; set; } = null!;

    public virtual ICollection<Character> CharacterAudioAssets { get; set; } = new List<Character>();

    public virtual ICollection<Character> CharacterStrokesAssets { get; set; } = new List<Character>();

    public virtual ContentVersion ContentVersion { get; set; } = null!;

    public virtual ICollection<TaskMediaLink> TaskMedia { get; set; } = new List<TaskMediaLink>();

    public virtual ICollection<TaskOption> TaskOptions { get; set; } = new List<TaskOption>();

    public virtual ICollection<LearningTask> Tasks { get; set; } = new List<LearningTask>();

    public virtual ICollection<WordMediaLink> WordMedia { get; set; } = new List<WordMediaLink>();

    public virtual ICollection<Word> Words { get; set; } = new List<Word>();
}
