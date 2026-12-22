using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class TaskToken
{
    public Guid Id { get; set; }

    public Guid TaskId { get; set; }

    public int CorrectPosition { get; set; }

    public string TextValue { get; set; } = null!;

    public virtual LearningTask LearningTask { get; set; } = null!;
}
