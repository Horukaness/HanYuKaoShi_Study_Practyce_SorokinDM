using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class AttemptAnswer
{
    public Guid Id { get; set; }

    public Guid AttemptId { get; set; }

    public Guid TaskId { get; set; }

    public Guid? SelectedOptionId { get; set; }

    public string? TextAnswer { get; set; }

    public bool IsSkipped { get; set; }

    public bool IsCorrect { get; set; }

    public DateTime AnsweredAt { get; set; }

    public virtual LearningAttempt Attempt { get; set; } = null!;

    public virtual LearningTask LearningTask { get; set; } = null!;

    public virtual TaskOption? TaskOption { get; set; }
}
