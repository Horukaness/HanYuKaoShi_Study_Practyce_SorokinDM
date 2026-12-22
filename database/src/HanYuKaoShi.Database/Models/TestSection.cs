using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class TestSection
{
    public Guid Id { get; set; }

    public Guid TestId { get; set; }

    public string Code { get; set; } = null!;

    public int Position { get; set; }

    public decimal MaxScore { get; set; }

    public virtual ICollection<AttemptSectionResult> AttemptSectionResults { get; set; } = new List<AttemptSectionResult>();

    public virtual TestDefinition Test { get; set; } = null!;

    public virtual ICollection<TestTask> TestTasks { get; set; } = new List<TestTask>();
}
