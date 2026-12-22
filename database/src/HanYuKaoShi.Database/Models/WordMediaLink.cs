using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class WordMediaLink
{
    public Guid WordId { get; set; }

    public Guid MediaAssetId { get; set; }

    public int Position { get; set; }

    public virtual MediaAsset MediaAsset { get; set; } = null!;

    public virtual Word Word { get; set; } = null!;
}
