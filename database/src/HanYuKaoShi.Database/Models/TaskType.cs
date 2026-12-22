using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class TaskType
{
    public string Code { get; set; } = null!;

    public string Title { get; set; } = null!;

    public string AnswerKind { get; set; } = null!;

    public virtual ICollection<LearningTask> Tasks { get; set; } = new List<LearningTask>();
}
