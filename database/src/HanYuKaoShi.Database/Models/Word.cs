using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class Word
{
    public Guid Id { get; set; }

    public Guid ContentVersionId { get; set; }

    public Guid ItemId { get; set; }

    public short HskLevelId { get; set; }

    public string Hanzi { get; set; } = null!;

    public string Pinyin { get; set; } = null!;

    public string Translation { get; set; } = null!;

    public Guid? AudioAssetId { get; set; }

    public virtual MediaAsset? AudioAsset { get; set; }

    public virtual ContentVersion ContentVersion { get; set; } = null!;

    public virtual HskLevel HskLevel { get; set; } = null!;

    public virtual StudyItem Item { get; set; } = null!;

    public virtual ICollection<LessonWord> LessonWords { get; set; } = new List<LessonWord>();

    public virtual ICollection<WordCharacter> WordCharacters { get; set; } = new List<WordCharacter>();

    public virtual ICollection<WordExample> WordExamples { get; set; } = new List<WordExample>();

    public virtual ICollection<WordMediaLink> WordMedia { get; set; } = new List<WordMediaLink>();

    public virtual ICollection<WordCategory> CategoryCodes { get; set; } = new List<WordCategory>();
}
