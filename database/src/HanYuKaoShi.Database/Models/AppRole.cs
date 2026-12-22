using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class AppRole
{
    public string Code { get; set; } = null!;

    public string Title { get; set; } = null!;

    public virtual ICollection<AppUser> AppUsers { get; set; } = new List<AppUser>();
}
