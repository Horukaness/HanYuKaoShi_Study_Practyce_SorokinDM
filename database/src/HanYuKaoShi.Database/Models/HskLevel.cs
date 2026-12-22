using System;
using System.Collections.Generic;

namespace HanYuKaoShi.Database.Models;

public partial class HskLevel
{
    public short Id { get; set; }

    public int VocabularyMinimum { get; set; }

    public int ListeningCount { get; set; }

    public int ReadingCount { get; set; }

    public int WritingCount { get; set; }

    public int OfficialSeconds { get; set; }

    public int WorkingSeconds { get; set; }

    public virtual ICollection<AttemptResult> AttemptResults { get; set; } = new List<AttemptResult>();

    public virtual ICollection<Character> Characters { get; set; } = new List<Character>();

    public virtual ICollection<Lesson> Lessons { get; set; } = new List<Lesson>();


    public virtual ICollection<LearningTask> Tasks { get; set; } = new List<LearningTask>();

    public virtual ICollection<TestDefinition> TestDefinitions { get; set; } = new List<TestDefinition>();

    public virtual ICollection<UserSetting> UserSettings { get; set; } = new List<UserSetting>();

    public virtual ICollection<Word> Words { get; set; } = new List<Word>();
}
