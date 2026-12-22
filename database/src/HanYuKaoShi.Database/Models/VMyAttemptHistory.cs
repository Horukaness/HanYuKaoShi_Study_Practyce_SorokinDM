using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class VMyAttemptHistory
{
    public Guid? AttemptId { get; set; }

    public Guid? UserId { get; set; }

    public Guid? ContentVersionId { get; set; }

    public string? ContentVersion { get; set; }

    public Guid? LessonId { get; set; }

    public Guid? TestId { get; set; }

    public string? Title { get; set; }

    public string? TestKind { get; set; }

    public short? HskLevelId { get; set; }

    public DateTime? StartedAt { get; set; }

    public DateTime? CompletedAt { get; set; }

    public int? CorrectCount { get; set; }

    public int? QuestionCount { get; set; }

    public decimal? Score { get; set; }

    public decimal? MaxScore { get; set; }

    public short? RecommendedLevel { get; set; }

    public string? RubricVersion { get; set; }
}
