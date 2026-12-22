using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class VMyStatistic
{
    public Guid? UserId { get; set; }

    public long? CompletedAttempts { get; set; }

    public long? CompletedLessons { get; set; }

    public long? LearningWords { get; set; }

    public long? LearningCharacters { get; set; }

    public long? DueReviews { get; set; }

    public long? CompletedReviews { get; set; }

    public long? CompletedExercises { get; set; }
}
