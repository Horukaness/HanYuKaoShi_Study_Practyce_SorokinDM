using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class TestDefinition
{
    public Guid Id { get; set; }

    public Guid ContentVersionId { get; set; }

    public string StableKey { get; set; } = null!;

    public string Kind { get; set; } = null!;

    public short? HskLevelId { get; set; }

    public string Title { get; set; } = null!;

    public int? DurationSeconds { get; set; }

    public bool IsActive { get; set; }

    public virtual ContentVersion ContentVersion { get; set; } = null!;

    public virtual HskLevel? HskLevel { get; set; }

    public virtual ICollection<LearningAttempt> LearningAttempts { get; set; } = new List<LearningAttempt>();

    public virtual ICollection<TestSection> TestSections { get; set; } = new List<TestSection>();
}
