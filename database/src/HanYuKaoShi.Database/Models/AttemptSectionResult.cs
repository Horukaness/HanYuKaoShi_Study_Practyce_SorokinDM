using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class AttemptSectionResult
{
    public Guid AttemptId { get; set; }

    public Guid SectionId { get; set; }

    public int CorrectCount { get; set; }

    public int QuestionCount { get; set; }

    public decimal Score { get; set; }

    public decimal MaxScore { get; set; }

    public virtual AttemptResult Attempt { get; set; } = null!;

    public virtual TestSection Section { get; set; } = null!;
}
