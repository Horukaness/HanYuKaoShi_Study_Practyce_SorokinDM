using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class TaskMediaLink
{
    public Guid TaskId { get; set; }

    public Guid MediaAssetId { get; set; }

    public int Position { get; set; }

    public virtual MediaAsset MediaAsset { get; set; } = null!;

    public virtual LearningTask LearningTask { get; set; } = null!;
}
