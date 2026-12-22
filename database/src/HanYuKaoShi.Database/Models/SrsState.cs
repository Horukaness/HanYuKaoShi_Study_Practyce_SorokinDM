using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class SrsState
{
    public Guid UserId { get; set; }

    public Guid ItemId { get; set; }

    public DateTime DueAt { get; set; }

    public decimal IntervalDays { get; set; }

    public decimal EaseFactor { get; set; }

    public int SuccessfulReviews { get; set; }

    public int ReviewCount { get; set; }

    public int Revision { get; set; }

    public DateTime? LastReviewedAt { get; set; }

    public virtual StudyItem Item { get; set; } = null!;

    public virtual ICollection<SrsReview> SrsReviews { get; set; } = new List<SrsReview>();

    public virtual AppUser User { get; set; } = null!;
}
