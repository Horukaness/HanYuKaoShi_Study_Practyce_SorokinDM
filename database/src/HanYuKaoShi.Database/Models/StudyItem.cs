using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class StudyItem
{
    public Guid Id { get; set; }

    public string StableKey { get; set; } = null!;

    public string Kind { get; set; } = null!;

    public virtual ICollection<Character> Characters { get; set; } = new List<Character>();

    public virtual ICollection<SrsState> SrsStates { get; set; } = new List<SrsState>();

    public virtual ICollection<Word> Words { get; set; } = new List<Word>();
}
