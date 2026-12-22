using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class LearningAttempt
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    public Guid ContentVersionId { get; set; }

    public Guid? LessonId { get; set; }

    public Guid? TestId { get; set; }

    public Guid DeviceId { get; set; }

    public string Status { get; set; } = null!;

    public DateTime StartedAt { get; set; }

    public DateTime? DeadlineAt { get; set; }

    public DateTime? CompletedAt { get; set; }

    public virtual ICollection<AttemptAnswer> AttemptAnswers { get; set; } = new List<AttemptAnswer>();

    public virtual AttemptResult? AttemptResult { get; set; }

    public virtual ContentVersion ContentVersion { get; set; } = null!;

    public virtual Lesson? Lesson { get; set; }

    public virtual TestDefinition? Test { get; set; }

    public virtual AppUser User { get; set; } = null!;
}
