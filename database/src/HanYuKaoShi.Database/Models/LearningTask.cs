using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class LearningTask
{
    public Guid Id { get; set; }

    public Guid ContentVersionId { get; set; }

    public string StableKey { get; set; } = null!;

    public short HskLevelId { get; set; }

    public string TypeCode { get; set; } = null!;

    public string Skill { get; set; } = null!;

    public string Prompt { get; set; } = null!;

    public string? Pinyin { get; set; }

    public string Explanation { get; set; } = null!;

    public Guid? MediaAssetId { get; set; }

    public virtual ICollection<AttemptAnswer> AttemptAnswers { get; set; } = new List<AttemptAnswer>();

    public virtual ContentVersion ContentVersion { get; set; } = null!;

    public virtual HskLevel HskLevel { get; set; } = null!;

    public virtual LessonTask? LessonTask { get; set; }

    public virtual MediaAsset? MediaAsset { get; set; }

    public virtual ICollection<TaskAcceptedAnswer> TaskAcceptedAnswers { get; set; } = new List<TaskAcceptedAnswer>();

    public virtual ICollection<TaskMediaLink> TaskMedia { get; set; } = new List<TaskMediaLink>();

    public virtual ICollection<TaskOption> TaskOptions { get; set; } = new List<TaskOption>();

    public virtual ICollection<TaskToken> TaskTokens { get; set; } = new List<TaskToken>();

    public virtual ICollection<TestTask> TestTasks { get; set; } = new List<TestTask>();

    public virtual TaskType TypeCodeNavigation { get; set; } = null!;
}
