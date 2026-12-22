using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class WordCategory
{
    public string Code { get; set; } = null!;

    public string Title { get; set; } = null!;

    public virtual ICollection<Word> Words { get; set; } = new List<Word>();
}
