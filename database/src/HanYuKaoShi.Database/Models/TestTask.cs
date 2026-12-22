using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class TestTask
{
    public Guid SectionId { get; set; }

    public Guid TaskId { get; set; }

    public int Position { get; set; }

    public decimal Weight { get; set; }

    public short PartNumber { get; set; }

    public virtual TestSection Section { get; set; } = null!;

    public virtual LearningTask LearningTask { get; set; } = null!;
}
