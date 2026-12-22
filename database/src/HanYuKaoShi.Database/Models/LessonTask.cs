using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class LessonTask
{
    public Guid LessonId { get; set; }

    public Guid TaskId { get; set; }

    public int Position { get; set; }

    public virtual ICollection<ExerciseResult> ExerciseResults { get; set; } = new List<ExerciseResult>();

    public virtual Lesson Lesson { get; set; } = null!;

    public virtual LearningTask LearningTask { get; set; } = null!;
}
