using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class VMyLessonProgress
{
    public Guid? UserId { get; set; }

    public Guid? LessonId { get; set; }

    public Guid? ContentVersionId { get; set; }

    public short? HskLevelId { get; set; }

    public string? Title { get; set; }

    public int? RequiredTasks { get; set; }

    public int? CompletedTasks { get; set; }

    public bool? IsCompleted { get; set; }
}
