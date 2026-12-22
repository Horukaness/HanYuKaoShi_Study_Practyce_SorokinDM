using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class ContentVersion
{
    public Guid Id { get; set; }

    public string Code { get; set; } = null!;

    public string Status { get; set; } = null!;

    public Guid CreatedBy { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime? PublishedAt { get; set; }

    public string? ManifestSha256 { get; set; }

    public string Description { get; set; } = null!;

    public short PackageSchema { get; set; }

    public string? FrozenPayload { get; set; }

    public virtual ICollection<Character> Characters { get; set; } = new List<Character>();

    public virtual AppUser CreatedByNavigation { get; set; } = null!;

    public virtual ICollection<ExerciseResult> ExerciseResults { get; set; } = new List<ExerciseResult>();

    public virtual ICollection<LearningAttempt> LearningAttempts { get; set; } = new List<LearningAttempt>();

    public virtual ICollection<Lesson> Lessons { get; set; } = new List<Lesson>();

    public virtual ICollection<MediaAsset> MediaAssets { get; set; } = new List<MediaAsset>();

    public virtual ICollection<LearningTask> Tasks { get; set; } = new List<LearningTask>();

    public virtual ICollection<TestDefinition> TestDefinitions { get; set; } = new List<TestDefinition>();

    public virtual ICollection<Word> Words { get; set; } = new List<Word>();
}
