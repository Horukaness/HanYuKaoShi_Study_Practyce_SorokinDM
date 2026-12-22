using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class AppUser
{
    public Guid Id { get; set; }

    public string Email { get; set; } = null!;

    public string PasswordHash { get; set; } = null!;

    public string DisplayName { get; set; } = null!;

    public string RoleCode { get; set; } = null!;

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }


    public virtual ICollection<ContentVersion> ContentVersions { get; set; } = new List<ContentVersion>();

    public virtual ICollection<DailyActivityReport> DailyActivityReports { get; set; } = new List<DailyActivityReport>();

    public virtual ICollection<ExerciseResult> ExerciseResults { get; set; } = new List<ExerciseResult>();

    public virtual ICollection<LearningAttempt> LearningAttempts { get; set; } = new List<LearningAttempt>();

    public virtual AppRole RoleCodeNavigation { get; set; } = null!;


    public virtual ICollection<SrsState> SrsStates { get; set; } = new List<SrsState>();

    public virtual ICollection<SyncOperation> SyncOperations { get; set; } = new List<SyncOperation>();

    public virtual ICollection<UserArchive> UserArchiveArchivedByNavigations { get; set; } = new List<UserArchive>();

    public virtual UserArchive? UserArchiveUser { get; set; }

    public virtual UserSetting? UserSetting { get; set; }
}
