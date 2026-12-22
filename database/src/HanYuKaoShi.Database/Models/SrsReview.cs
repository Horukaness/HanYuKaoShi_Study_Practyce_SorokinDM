using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class SrsReview
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    public Guid ItemId { get; set; }

    public int ExpectedRevision { get; set; }

    public string Rating { get; set; } = null!;

    public DateTime ReviewedAt { get; set; }

    public DateTime NextDueAt { get; set; }

    public decimal NextIntervalDays { get; set; }

    public decimal NextEaseFactor { get; set; }

    public int RevisionAfter { get; set; }

    public virtual SrsState SrsState { get; set; } = null!;
}
