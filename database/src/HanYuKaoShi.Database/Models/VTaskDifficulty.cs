using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class VTaskDifficulty
{
    public Guid? TaskId { get; set; }

    public short? HskLevelId { get; set; }

    public string? Skill { get; set; }

    public string? Prompt { get; set; }

    public long? Answers { get; set; }

    public long? Errors { get; set; }

    public decimal? ErrorPercent { get; set; }
}
