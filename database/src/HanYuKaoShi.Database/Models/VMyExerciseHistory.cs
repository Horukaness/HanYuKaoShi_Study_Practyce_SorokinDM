using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class VMyExerciseHistory
{
    public Guid? Id { get; set; }

    public Guid? UserId { get; set; }

    public Guid? ContentVersionId { get; set; }

    public Guid? LessonId { get; set; }

    public Guid? TaskId { get; set; }

    public Guid? SelectedOptionId { get; set; }

    public string? TextAnswer { get; set; }

    public bool? IsSkipped { get; set; }

    public bool? IsCorrect { get; set; }

    public DateTime? StartedAt { get; set; }

    public DateTime? CompletedAt { get; set; }
}
