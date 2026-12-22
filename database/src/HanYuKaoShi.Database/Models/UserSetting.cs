using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class UserSetting
{
    public Guid UserId { get; set; }

    public short? TargetLevel { get; set; }

    public bool RemindersEnabled { get; set; }

    public short ReminderHour { get; set; }

    public short ReminderMinute { get; set; }

    public string TimeZone { get; set; } = null!;

    public int Revision { get; set; }

    public virtual HskLevel? TargetLevelNavigation { get; set; }

    public virtual AppUser User { get; set; } = null!;
}
