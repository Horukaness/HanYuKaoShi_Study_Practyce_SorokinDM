using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class LessonWord
{
    public Guid LessonId { get; set; }

    public Guid WordId { get; set; }

    public int Position { get; set; }

    public virtual Lesson Lesson { get; set; } = null!;

    public virtual Word Word { get; set; } = null!;
}
