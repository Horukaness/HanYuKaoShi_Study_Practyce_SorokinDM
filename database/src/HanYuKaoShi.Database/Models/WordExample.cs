using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class WordExample
{
    public Guid Id { get; set; }

    public Guid WordId { get; set; }

    public int Position { get; set; }

    public string Hanzi { get; set; } = null!;

    public string Pinyin { get; set; } = null!;

    public string Translation { get; set; } = null!;

    public virtual Word Word { get; set; } = null!;
}
