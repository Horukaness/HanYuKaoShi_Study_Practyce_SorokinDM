using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class WordCharacter
{
    public Guid WordId { get; set; }

    public int Position { get; set; }

    public Guid CharacterId { get; set; }

    public virtual Character Character { get; set; } = null!;

    public virtual Word Word { get; set; } = null!;
}
