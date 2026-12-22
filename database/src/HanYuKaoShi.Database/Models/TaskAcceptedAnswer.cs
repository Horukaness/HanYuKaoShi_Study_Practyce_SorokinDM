using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class TaskAcceptedAnswer
{
    public Guid TaskId { get; set; }

    public string TextValue { get; set; } = null!;

    public virtual LearningTask LearningTask { get; set; } = null!;
}
