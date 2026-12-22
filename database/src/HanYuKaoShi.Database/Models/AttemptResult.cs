using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class AttemptResult
{
    public Guid AttemptId { get; set; }

    public int CorrectCount { get; set; }

    public int QuestionCount { get; set; }

    public decimal Score { get; set; }

    public decimal MaxScore { get; set; }

    public short? RecommendedLevel { get; set; }

    public string RubricVersion { get; set; } = null!;

    public DateTime CalculatedAt { get; set; }

    public virtual LearningAttempt Attempt { get; set; } = null!;

    public virtual ICollection<AttemptSectionResult> AttemptSectionResults { get; set; } = new List<AttemptSectionResult>();

    public virtual HskLevel? RecommendedLevelNavigation { get; set; }
}
