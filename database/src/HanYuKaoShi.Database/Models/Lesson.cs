using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class Lesson
{
    public Guid Id { get; set; }

    public Guid ContentVersionId { get; set; }

    public string StableKey { get; set; } = null!;

    public short HskLevelId { get; set; }

    public string Title { get; set; } = null!;

    public string Theory { get; set; } = null!;

    public int Position { get; set; }

    public bool IsEnabled { get; set; }

    public virtual ContentVersion ContentVersion { get; set; } = null!;

    public virtual HskLevel HskLevel { get; set; } = null!;

    public virtual ICollection<LearningAttempt> LearningAttempts { get; set; } = new List<LearningAttempt>();

    public virtual ICollection<LessonTask> LessonTasks { get; set; } = new List<LessonTask>();

    public virtual ICollection<LessonWord> LessonWords { get; set; } = new List<LessonWord>();
}
