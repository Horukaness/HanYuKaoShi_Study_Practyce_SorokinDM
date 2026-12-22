using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class UserArchive
{
    public Guid UserId { get; set; }

    public DateTime ArchivedAt { get; set; }

    public Guid ArchivedBy { get; set; }

    public string Reason { get; set; } = null!;

    public virtual AppUser ArchivedByNavigation { get; set; } = null!;

    public virtual AppUser User { get; set; } = null!;
}
