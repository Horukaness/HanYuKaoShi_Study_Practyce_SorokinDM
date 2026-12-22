using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class DailyActivityReport
{
    public DateOnly ActivityDate { get; set; }

    public Guid UserId { get; set; }

    public int CompletedAttempts { get; set; }

    public int CorrectAnswers { get; set; }

    public int TotalAnswers { get; set; }

    public int SrsReviews { get; set; }

    public DateTime RefreshedAt { get; set; }

    public int CompletedExercises { get; set; }

    public virtual AppUser User { get; set; } = null!;
}
