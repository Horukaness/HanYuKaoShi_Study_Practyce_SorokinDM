using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class VMySrsQueue
{
    public Guid? UserId { get; set; }

    public Guid? ItemId { get; set; }

    public DateTime? DueAt { get; set; }

    public decimal? IntervalDays { get; set; }

    public decimal? EaseFactor { get; set; }

    public int? SuccessfulReviews { get; set; }

    public int? ReviewCount { get; set; }

    public int? Revision { get; set; }

    public DateTime? LastReviewedAt { get; set; }

    public string? Kind { get; set; }

    public string? StableKey { get; set; }
}
