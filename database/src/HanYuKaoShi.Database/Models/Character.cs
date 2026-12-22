using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class Character
{
    public Guid Id { get; set; }

    public Guid ContentVersionId { get; set; }

    public Guid ItemId { get; set; }

    public short HskLevelId { get; set; }

    public string Hanzi { get; set; } = null!;

    public string Pinyin { get; set; } = null!;

    public string Translation { get; set; } = null!;

    public Guid? AudioAssetId { get; set; }

    public Guid? StrokesAssetId { get; set; }

    public virtual MediaAsset? AudioAsset { get; set; }

    public virtual ContentVersion ContentVersion { get; set; } = null!;

    public virtual HskLevel HskLevel { get; set; } = null!;

    public virtual StudyItem Item { get; set; } = null!;

    public virtual MediaAsset? StrokesAsset { get; set; }

    public virtual ICollection<WordCharacter> WordCharacters { get; set; } = new List<WordCharacter>();
}
