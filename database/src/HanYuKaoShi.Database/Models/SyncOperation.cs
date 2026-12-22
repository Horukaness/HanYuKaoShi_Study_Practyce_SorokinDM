using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class SyncOperation
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    public Guid DeviceId { get; set; }

    public string OperationType { get; set; } = null!;

    public string PayloadSha256 { get; set; } = null!;

    public DateTime OccurredAt { get; set; }

    public DateTime ReceivedAt { get; set; }

    public string Status { get; set; } = null!;

    public virtual ExerciseResult? ExerciseResult { get; set; }


    public virtual AppUser User { get; set; } = null!;
}
