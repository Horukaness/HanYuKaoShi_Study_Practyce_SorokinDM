using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class TaskOption
{
    public Guid Id { get; set; }

    public Guid TaskId { get; set; }

    public int Position { get; set; }

    public string TextValue { get; set; } = null!;

    public Guid? MediaAssetId { get; set; }

    public bool IsCorrect { get; set; }

    public virtual ICollection<AttemptAnswer> AttemptAnswers { get; set; } = new List<AttemptAnswer>();

    public virtual ICollection<ExerciseResult> ExerciseResults { get; set; } = new List<ExerciseResult>();

    public virtual MediaAsset? MediaAsset { get; set; }

    public virtual LearningTask LearningTask { get; set; } = null!;
}
