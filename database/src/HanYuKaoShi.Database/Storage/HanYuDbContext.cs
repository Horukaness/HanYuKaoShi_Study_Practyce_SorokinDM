using System;
using System.Collections.Generic;
using HanYuKaoShi.Database.Models;
using Microsoft.EntityFrameworkCore;

namespace HanYuKaoShi.Database.Storage;

public partial class HanYuDbContext : DbContext
{
    public HanYuDbContext(DbContextOptions<HanYuDbContext> options)
        : base(options)
    {
    }

    public virtual DbSet<AppRole> AppRoles { get; set; }

    public virtual DbSet<AppUser> AppUsers { get; set; }

    public virtual DbSet<AttemptAnswer> AttemptAnswers { get; set; }

    public virtual DbSet<AttemptResult> AttemptResults { get; set; }

    public virtual DbSet<AttemptSectionResult> AttemptSectionResults { get; set; }


    public virtual DbSet<Character> Characters { get; set; }

    public virtual DbSet<ContentVersion> ContentVersions { get; set; }

    public virtual DbSet<DailyActivityReport> DailyActivityReports { get; set; }

    public virtual DbSet<ExerciseResult> ExerciseResults { get; set; }

    public virtual DbSet<HskLevel> HskLevels { get; set; }

    public virtual DbSet<LearningAttempt> LearningAttempts { get; set; }

    public virtual DbSet<Lesson> Lessons { get; set; }

    public virtual DbSet<LessonTask> LessonTasks { get; set; }

    public virtual DbSet<LessonWord> LessonWords { get; set; }

    public virtual DbSet<MediaAsset> MediaAssets { get; set; }


    public virtual DbSet<SrsReview> SrsReviews { get; set; }

    public virtual DbSet<SrsState> SrsStates { get; set; }

    public virtual DbSet<StudyItem> StudyItems { get; set; }

    public virtual DbSet<SyncOperation> SyncOperations { get; set; }

    public virtual DbSet<LearningTask> Tasks { get; set; }

    public virtual DbSet<TaskAcceptedAnswer> TaskAcceptedAnswers { get; set; }

    public virtual DbSet<TaskMediaLink> TaskMedia { get; set; }

    public virtual DbSet<TaskOption> TaskOptions { get; set; }

    public virtual DbSet<TaskToken> TaskTokens { get; set; }

    public virtual DbSet<TaskType> TaskTypes { get; set; }

    public virtual DbSet<TestDefinition> TestDefinitions { get; set; }

    public virtual DbSet<TestSection> TestSections { get; set; }

    public virtual DbSet<TestTask> TestTasks { get; set; }

    public virtual DbSet<UserArchive> UserArchives { get; set; }

    public virtual DbSet<UserSetting> UserSettings { get; set; }

    public virtual DbSet<VLessonProgress> VLessonProgresses { get; set; }

    public virtual DbSet<VMyAttemptHistory> VMyAttemptHistories { get; set; }

    public virtual DbSet<VMyExerciseHistory> VMyExerciseHistories { get; set; }

    public virtual DbSet<VMyLessonProgress> VMyLessonProgresses { get; set; }

    public virtual DbSet<VMySrsQueue> VMySrsQueues { get; set; }

    public virtual DbSet<VMyStatistic> VMyStatistics { get; set; }

    public virtual DbSet<VTaskDifficulty> VTaskDifficulties { get; set; }

    public virtual DbSet<Word> Words { get; set; }

    public virtual DbSet<WordCategory> WordCategories { get; set; }

    public virtual DbSet<WordCharacter> WordCharacters { get; set; }

    public virtual DbSet<WordExample> WordExamples { get; set; }

    public virtual DbSet<WordMediaLink> WordMedia { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<AppRole>(entity =>
        {
            entity.HasKey(e => e.Code).HasName("app_role_pkey");

            entity.ToTable("app_role", "hanyu");

            entity.Property(e => e.Code).HasColumnName("code");
            entity.Property(e => e.Title).HasColumnName("title");
        });

        modelBuilder.Entity<AppUser>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("app_user_pkey");

            entity.ToTable("app_user", "hanyu");

            entity.HasIndex(e => e.Email, "app_user_email_key").IsUnique();

            entity.HasIndex(e => e.RoleCode, "ix_app_user_role");

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.DisplayName).HasColumnName("display_name");
            entity.Property(e => e.Email).HasColumnName("email");
            entity.Property(e => e.PasswordHash).HasColumnName("password_hash");
            entity.Property(e => e.RoleCode).HasColumnName("role_code");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'active'::text")
                .HasColumnName("status");

            entity.HasOne(d => d.RoleCodeNavigation).WithMany(p => p.AppUsers)
                .HasForeignKey(d => d.RoleCode)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("app_user_role_code_fkey");
        });

        modelBuilder.Entity<AttemptAnswer>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("attempt_answer_pkey");

            entity.ToTable("attempt_answer", "hanyu");

            entity.HasIndex(e => new { e.AttemptId, e.TaskId }, "attempt_answer_attempt_id_task_id_key").IsUnique();

            entity.HasIndex(e => new { e.TaskId, e.SelectedOptionId }, "ix_answer_option").HasFilter("(selected_option_id IS NOT NULL)");

            entity.HasIndex(e => e.TaskId, "ix_answer_task");

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.AnsweredAt).HasColumnName("answered_at");
            entity.Property(e => e.AttemptId).HasColumnName("attempt_id");
            entity.Property(e => e.IsCorrect).HasColumnName("is_correct");
            entity.Property(e => e.IsSkipped).HasColumnName("is_skipped");
            entity.Property(e => e.SelectedOptionId).HasColumnName("selected_option_id");
            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.TextAnswer).HasColumnName("text_answer");

            entity.HasOne(d => d.Attempt).WithMany(p => p.AttemptAnswers)
                .HasForeignKey(d => d.AttemptId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("attempt_answer_attempt_id_fkey");

            entity.HasOne(d => d.LearningTask).WithMany(p => p.AttemptAnswers)
                .HasForeignKey(d => d.TaskId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("attempt_answer_task_id_fkey");

            entity.HasOne(d => d.TaskOption).WithMany(p => p.AttemptAnswers)
                .HasPrincipalKey(p => new { p.TaskId, p.Id })
                .HasForeignKey(d => new { d.TaskId, d.SelectedOptionId })
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("attempt_answer_task_id_selected_option_id_fkey");
        });

        modelBuilder.Entity<AttemptResult>(entity =>
        {
            entity.HasKey(e => e.AttemptId).HasName("attempt_result_pkey");

            entity.ToTable("attempt_result", "hanyu");

            entity.Property(e => e.AttemptId)
                .ValueGeneratedNever()
                .HasColumnName("attempt_id");
            entity.Property(e => e.CalculatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("calculated_at");
            entity.Property(e => e.CorrectCount).HasColumnName("correct_count");
            entity.Property(e => e.MaxScore)
                .HasPrecision(10, 2)
                .HasColumnName("max_score");
            entity.Property(e => e.QuestionCount).HasColumnName("question_count");
            entity.Property(e => e.RecommendedLevel).HasColumnName("recommended_level");
            entity.Property(e => e.RubricVersion).HasColumnName("rubric_version");
            entity.Property(e => e.Score)
                .HasPrecision(10, 2)
                .HasColumnName("score");

            entity.HasOne(d => d.Attempt).WithOne(p => p.AttemptResult)
                .HasForeignKey<AttemptResult>(d => d.AttemptId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("attempt_result_attempt_id_fkey");

            entity.HasOne(d => d.RecommendedLevelNavigation).WithMany(p => p.AttemptResults)
                .HasForeignKey(d => d.RecommendedLevel)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("attempt_result_recommended_level_fkey");
        });

        modelBuilder.Entity<AttemptSectionResult>(entity =>
        {
            entity.HasKey(e => new { e.AttemptId, e.SectionId }).HasName("attempt_section_result_pkey");

            entity.ToTable("attempt_section_result", "hanyu");

            entity.HasIndex(e => e.SectionId, "ix_section_result_section");

            entity.Property(e => e.AttemptId).HasColumnName("attempt_id");
            entity.Property(e => e.SectionId).HasColumnName("section_id");
            entity.Property(e => e.CorrectCount).HasColumnName("correct_count");
            entity.Property(e => e.MaxScore)
                .HasPrecision(10, 2)
                .HasColumnName("max_score");
            entity.Property(e => e.QuestionCount).HasColumnName("question_count");
            entity.Property(e => e.Score)
                .HasPrecision(10, 2)
                .HasColumnName("score");

            entity.HasOne(d => d.Attempt).WithMany(p => p.AttemptSectionResults)
                .HasForeignKey(d => d.AttemptId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("attempt_section_result_attempt_id_fkey");

            entity.HasOne(d => d.Section).WithMany(p => p.AttemptSectionResults)
                .HasForeignKey(d => d.SectionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("attempt_section_result_section_id_fkey");
        });


        modelBuilder.Entity<Character>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("character_pkey");

            entity.ToTable("character", "hanyu");

            entity.HasIndex(e => new { e.ContentVersionId, e.ItemId }, "character_content_version_id_item_id_key").IsUnique();

            entity.HasIndex(e => e.AudioAssetId, "ix_character_audio").HasFilter("(audio_asset_id IS NOT NULL)");

            entity.HasIndex(e => e.ItemId, "ix_character_item");

            entity.HasIndex(e => new { e.ContentVersionId, e.HskLevelId }, "ix_character_level");

            entity.HasIndex(e => e.StrokesAssetId, "ix_character_strokes").HasFilter("(strokes_asset_id IS NOT NULL)");

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.AudioAssetId).HasColumnName("audio_asset_id");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.Hanzi).HasColumnName("hanzi");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.ItemId).HasColumnName("item_id");
            entity.Property(e => e.Pinyin).HasColumnName("pinyin");
            entity.Property(e => e.StrokesAssetId).HasColumnName("strokes_asset_id");
            entity.Property(e => e.Translation).HasColumnName("translation");

            entity.HasOne(d => d.AudioAsset).WithMany(p => p.CharacterAudioAssets)
                .HasForeignKey(d => d.AudioAssetId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("character_audio_asset_id_fkey");

            entity.HasOne(d => d.ContentVersion).WithMany(p => p.Characters)
                .HasForeignKey(d => d.ContentVersionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("character_content_version_id_fkey");

            entity.HasOne(d => d.HskLevel).WithMany(p => p.Characters)
                .HasForeignKey(d => d.HskLevelId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("character_hsk_level_id_fkey");

            entity.HasOne(d => d.Item).WithMany(p => p.Characters)
                .HasForeignKey(d => d.ItemId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("character_item_id_fkey");

            entity.HasOne(d => d.StrokesAsset).WithMany(p => p.CharacterStrokesAssets)
                .HasForeignKey(d => d.StrokesAssetId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("character_strokes_asset_id_fkey");
        });

        modelBuilder.Entity<ContentVersion>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("content_version_pkey");

            entity.ToTable("content_version", "hanyu");

            entity.HasIndex(e => e.Code, "content_version_code_key").IsUnique();

            entity.HasIndex(e => e.CreatedBy, "ix_content_version_creator");

            entity.HasIndex(e => new { e.Status, e.PublishedAt }, "ix_content_version_status").IsDescending(false, true);

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.Code).HasColumnName("code");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.Description)
                .HasDefaultValueSql("''::text")
                .HasColumnName("description");
            entity.Property(e => e.ManifestSha256).HasColumnName("manifest_sha256");
            entity.Property(e => e.FrozenPayload).HasColumnType("jsonb").HasColumnName("frozen_payload");
            entity.Property(e => e.PackageSchema)
                .HasDefaultValue((short)2)
                .HasColumnName("package_schema");
            entity.Property(e => e.PublishedAt).HasColumnName("published_at");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'draft'::text")
                .HasColumnName("status");

            entity.HasOne(d => d.CreatedByNavigation).WithMany(p => p.ContentVersions)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("content_version_created_by_fkey");
        });

        modelBuilder.Entity<DailyActivityReport>(entity =>
        {
            entity.HasKey(e => new { e.ActivityDate, e.UserId }).HasName("daily_activity_report_pkey");

            entity.ToTable("daily_activity_report", "hanyu");

            entity.HasIndex(e => new { e.UserId, e.ActivityDate }, "ix_daily_report_user").IsDescending(false, true);

            entity.Property(e => e.ActivityDate).HasColumnName("activity_date");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.CompletedAttempts).HasColumnName("completed_attempts");
            entity.Property(e => e.CompletedExercises).HasColumnName("completed_exercises");
            entity.Property(e => e.CorrectAnswers).HasColumnName("correct_answers");
            entity.Property(e => e.RefreshedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("refreshed_at");
            entity.Property(e => e.SrsReviews).HasColumnName("srs_reviews");
            entity.Property(e => e.TotalAnswers).HasColumnName("total_answers");

            entity.HasOne(d => d.User).WithMany(p => p.DailyActivityReports)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("daily_activity_report_user_id_fkey");
        });

        modelBuilder.Entity<ExerciseResult>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("exercise_result_pkey");

            entity.ToTable("exercise_result", "hanyu");

            entity.HasIndex(e => new { e.LessonId, e.TaskId }, "ix_exercise_lesson_task");

            entity.HasIndex(e => new { e.TaskId, e.SelectedOptionId }, "ix_exercise_task_option");

            entity.HasIndex(e => new { e.UserId, e.CompletedAt }, "ix_exercise_user_date").IsDescending(false, true);

            entity.HasIndex(e => e.ContentVersionId, "ix_exercise_version");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.CompletedAt).HasColumnName("completed_at");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.IsCorrect).HasColumnName("is_correct");
            entity.Property(e => e.IsSkipped).HasColumnName("is_skipped");
            entity.Property(e => e.LessonId).HasColumnName("lesson_id");
            entity.Property(e => e.SelectedOptionId).HasColumnName("selected_option_id");
            entity.Property(e => e.StartedAt).HasColumnName("started_at");
            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.TextAnswer).HasColumnName("text_answer");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.ContentVersion).WithMany(p => p.ExerciseResults)
                .HasForeignKey(d => d.ContentVersionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("exercise_result_content_version_id_fkey");

            entity.HasOne(d => d.IdNavigation).WithOne(p => p.ExerciseResult)
                .HasForeignKey<ExerciseResult>(d => d.Id)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("exercise_result_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.ExerciseResults)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("exercise_result_user_id_fkey");

            entity.HasOne(d => d.LessonTask).WithMany(p => p.ExerciseResults)
                .HasForeignKey(d => new { d.LessonId, d.TaskId })
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("exercise_result_lesson_id_task_id_fkey");

            entity.HasOne(d => d.TaskOption).WithMany(p => p.ExerciseResults)
                .HasPrincipalKey(p => new { p.TaskId, p.Id })
                .HasForeignKey(d => new { d.TaskId, d.SelectedOptionId })
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("exercise_result_task_id_selected_option_id_fkey");
        });

        modelBuilder.Entity<HskLevel>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("hsk_level_pkey");

            entity.ToTable("hsk_level", "hanyu");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.ListeningCount).HasColumnName("listening_count");
            entity.Property(e => e.OfficialSeconds).HasColumnName("official_seconds");
            entity.Property(e => e.ReadingCount).HasColumnName("reading_count");
            entity.Property(e => e.VocabularyMinimum).HasColumnName("vocabulary_minimum");
            entity.Property(e => e.WorkingSeconds).HasColumnName("working_seconds");
            entity.Property(e => e.WritingCount).HasColumnName("writing_count");
        });

        modelBuilder.Entity<LearningAttempt>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("learning_attempt_pkey");

            entity.ToTable("learning_attempt", "hanyu");

            entity.HasIndex(e => e.LessonId, "ix_attempt_lesson").HasFilter("(lesson_id IS NOT NULL)");

            entity.HasIndex(e => e.TestId, "ix_attempt_test").HasFilter("(test_id IS NOT NULL)");

            entity.HasIndex(e => new { e.UserId, e.CompletedAt }, "ix_attempt_user_date")
                .IsDescending(false, true)
                .HasFilter("(status = 'completed'::text)");

            entity.HasIndex(e => new { e.UserId, e.Status, e.StartedAt }, "ix_attempt_user_status").IsDescending(false, false, true);

            entity.HasIndex(e => e.ContentVersionId, "ix_attempt_version");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.CompletedAt).HasColumnName("completed_at");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.DeadlineAt).HasColumnName("deadline_at");
            entity.Property(e => e.DeviceId).HasColumnName("device_id");
            entity.Property(e => e.LessonId).HasColumnName("lesson_id");
            entity.Property(e => e.StartedAt).HasColumnName("started_at");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'in_progress'::text")
                .HasColumnName("status");
            entity.Property(e => e.TestId).HasColumnName("test_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.ContentVersion).WithMany(p => p.LearningAttempts)
                .HasForeignKey(d => d.ContentVersionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("learning_attempt_content_version_id_fkey");

            entity.HasOne(d => d.Lesson).WithMany(p => p.LearningAttempts)
                .HasForeignKey(d => d.LessonId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("learning_attempt_lesson_id_fkey");

            entity.HasOne(d => d.Test).WithMany(p => p.LearningAttempts)
                .HasForeignKey(d => d.TestId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("learning_attempt_test_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.LearningAttempts)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("learning_attempt_user_id_fkey");
        });

        modelBuilder.Entity<Lesson>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("lesson_pkey");

            entity.ToTable("lesson", "hanyu");

            entity.HasIndex(e => new { e.ContentVersionId, e.HskLevelId, e.Position }, "lesson_content_version_id_hsk_level_id_position_key").IsUnique();

            entity.HasIndex(e => new { e.ContentVersionId, e.StableKey }, "lesson_content_version_id_stable_key_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.IsEnabled)
                .HasDefaultValue(true)
                .HasColumnName("is_enabled");
            entity.Property(e => e.Position).HasColumnName("position");
            entity.Property(e => e.StableKey).HasColumnName("stable_key");
            entity.Property(e => e.Theory).HasColumnName("theory");
            entity.Property(e => e.Title).HasColumnName("title");

            entity.HasOne(d => d.ContentVersion).WithMany(p => p.Lessons)
                .HasForeignKey(d => d.ContentVersionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("lesson_content_version_id_fkey");

            entity.HasOne(d => d.HskLevel).WithMany(p => p.Lessons)
                .HasForeignKey(d => d.HskLevelId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("lesson_hsk_level_id_fkey");
        });

        modelBuilder.Entity<LessonTask>(entity =>
        {
            entity.HasKey(e => new { e.LessonId, e.TaskId }).HasName("lesson_task_pkey");

            entity.ToTable("lesson_task", "hanyu");

            entity.HasIndex(e => new { e.TaskId, e.LessonId }, "ix_lesson_task_reverse");

            entity.HasIndex(e => new { e.LessonId, e.Position }, "lesson_task_lesson_id_position_key").IsUnique();

            entity.HasIndex(e => e.TaskId, "uq_lesson_task_owner").IsUnique();

            entity.Property(e => e.LessonId).HasColumnName("lesson_id");
            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.Position).HasColumnName("position");

            entity.HasOne(d => d.Lesson).WithMany(p => p.LessonTasks)
                .HasForeignKey(d => d.LessonId)
                .HasConstraintName("lesson_task_lesson_id_fkey");

            entity.HasOne(d => d.LearningTask).WithOne(p => p.LessonTask)
                .HasForeignKey<LessonTask>(d => d.TaskId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("lesson_task_task_id_fkey");
        });

        modelBuilder.Entity<LessonWord>(entity =>
        {
            entity.HasKey(e => new { e.LessonId, e.WordId }).HasName("lesson_word_pkey");

            entity.ToTable("lesson_word", "hanyu");

            entity.HasIndex(e => new { e.WordId, e.LessonId }, "ix_lesson_word_reverse");

            entity.HasIndex(e => new { e.LessonId, e.Position }, "lesson_word_lesson_id_position_key").IsUnique();

            entity.Property(e => e.LessonId).HasColumnName("lesson_id");
            entity.Property(e => e.WordId).HasColumnName("word_id");
            entity.Property(e => e.Position).HasColumnName("position");

            entity.HasOne(d => d.Lesson).WithMany(p => p.LessonWords)
                .HasForeignKey(d => d.LessonId)
                .HasConstraintName("lesson_word_lesson_id_fkey");

            entity.HasOne(d => d.Word).WithMany(p => p.LessonWords)
                .HasForeignKey(d => d.WordId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("lesson_word_word_id_fkey");
        });

        modelBuilder.Entity<MediaAsset>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("media_asset_pkey");

            entity.ToTable("media_asset", "hanyu");

            entity.HasIndex(e => e.ContentVersionId, "ix_media_version");

            entity.HasIndex(e => new { e.ContentVersionId, e.RelativePath }, "media_asset_content_version_id_relative_path_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.Attribution)
                .HasDefaultValueSql("''::text")
                .HasColumnName("attribution");
            entity.Property(e => e.ByteSize).HasColumnName("byte_size");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.Kind).HasColumnName("kind");
            entity.Property(e => e.License).HasColumnName("license");
            entity.Property(e => e.MimeType).HasColumnName("mime_type");
            entity.Property(e => e.RelativePath).HasColumnName("relative_path");
            entity.Property(e => e.Sha256).HasColumnName("sha256");
            entity.Property(e => e.SourceUrl)
                .HasDefaultValueSql("''::text")
                .HasColumnName("source_url");

            entity.HasOne(d => d.ContentVersion).WithMany(p => p.MediaAssets)
                .HasForeignKey(d => d.ContentVersionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("media_asset_content_version_id_fkey");
        });


        modelBuilder.Entity<SrsReview>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("srs_review_pkey");

            entity.ToTable("srs_review", "hanyu");

            entity.HasIndex(e => new { e.UserId, e.ReviewedAt }, "ix_srs_review_user_date").IsDescending(false, true);

            entity.HasIndex(e => new { e.UserId, e.ItemId, e.ExpectedRevision }, "srs_review_user_id_item_id_expected_revision_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.ExpectedRevision).HasColumnName("expected_revision");
            entity.Property(e => e.ItemId).HasColumnName("item_id");
            entity.Property(e => e.NextDueAt).HasColumnName("next_due_at");
            entity.Property(e => e.NextEaseFactor)
                .HasPrecision(6, 3)
                .HasColumnName("next_ease_factor");
            entity.Property(e => e.NextIntervalDays)
                .HasPrecision(12, 6)
                .HasColumnName("next_interval_days");
            entity.Property(e => e.Rating).HasColumnName("rating");
            entity.Property(e => e.ReviewedAt).HasColumnName("reviewed_at");
            entity.Property(e => e.RevisionAfter).HasColumnName("revision_after");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.SrsState).WithMany(p => p.SrsReviews)
                .HasForeignKey(d => new { d.UserId, d.ItemId })
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("srs_review_user_id_item_id_fkey");
        });

        modelBuilder.Entity<SrsState>(entity =>
        {
            entity.HasKey(e => new { e.UserId, e.ItemId }).HasName("srs_state_pkey");

            entity.ToTable("srs_state", "hanyu");

            entity.HasIndex(e => new { e.UserId, e.DueAt }, "ix_srs_due");

            entity.HasIndex(e => e.ItemId, "ix_srs_item");

            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.ItemId).HasColumnName("item_id");
            entity.Property(e => e.DueAt).HasColumnName("due_at");
            entity.Property(e => e.EaseFactor)
                .HasPrecision(6, 3)
                .HasDefaultValue(2.5m)
                .HasColumnName("ease_factor");
            entity.Property(e => e.IntervalDays)
                .HasPrecision(12, 6)
                .HasColumnName("interval_days");
            entity.Property(e => e.LastReviewedAt).HasColumnName("last_reviewed_at");
            entity.Property(e => e.ReviewCount).HasColumnName("review_count");
            entity.Property(e => e.Revision).HasColumnName("revision");
            entity.Property(e => e.SuccessfulReviews).HasColumnName("successful_reviews");

            entity.HasOne(d => d.Item).WithMany(p => p.SrsStates)
                .HasForeignKey(d => d.ItemId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("srs_state_item_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.SrsStates)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("srs_state_user_id_fkey");
        });

        modelBuilder.Entity<StudyItem>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("study_item_pkey");

            entity.ToTable("study_item", "hanyu");

            entity.HasIndex(e => e.StableKey, "study_item_stable_key_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.Kind).HasColumnName("kind");
            entity.Property(e => e.StableKey).HasColumnName("stable_key");
        });

        modelBuilder.Entity<SyncOperation>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("sync_operation_pkey");

            entity.ToTable("sync_operation", "hanyu");

            entity.HasIndex(e => new { e.UserId, e.ReceivedAt }, "ix_sync_user_date").IsDescending(false, true);

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.DeviceId).HasColumnName("device_id");
            entity.Property(e => e.OccurredAt).HasColumnName("occurred_at");
            entity.Property(e => e.OperationType).HasColumnName("operation_type");
            entity.Property(e => e.PayloadSha256).HasColumnName("payload_sha256");
            entity.Property(e => e.ReceivedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("received_at");
            entity.Property(e => e.Status).HasColumnName("status");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.SyncOperations)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("sync_operation_user_id_fkey");
        });

        modelBuilder.Entity<LearningTask>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("task_pkey");

            entity.ToTable("task", "hanyu");

            entity.HasIndex(e => new { e.ContentVersionId, e.HskLevelId, e.Skill }, "ix_task_level");

            entity.HasIndex(e => e.MediaAssetId, "ix_task_media").HasFilter("(media_asset_id IS NOT NULL)");

            entity.HasIndex(e => e.TypeCode, "ix_task_type");

            entity.HasIndex(e => new { e.ContentVersionId, e.StableKey }, "task_content_version_id_stable_key_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.Explanation).HasColumnName("explanation");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.MediaAssetId).HasColumnName("media_asset_id");
            entity.Property(e => e.Pinyin).HasColumnName("pinyin");
            entity.Property(e => e.Prompt).HasColumnName("prompt");
            entity.Property(e => e.Skill).HasColumnName("skill");
            entity.Property(e => e.StableKey).HasColumnName("stable_key");
            entity.Property(e => e.TypeCode).HasColumnName("type_code");

            entity.HasOne(d => d.ContentVersion).WithMany(p => p.Tasks)
                .HasForeignKey(d => d.ContentVersionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("task_content_version_id_fkey");

            entity.HasOne(d => d.HskLevel).WithMany(p => p.Tasks)
                .HasForeignKey(d => d.HskLevelId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("task_hsk_level_id_fkey");

            entity.HasOne(d => d.MediaAsset).WithMany(p => p.Tasks)
                .HasForeignKey(d => d.MediaAssetId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("task_media_asset_id_fkey");

            entity.HasOne(d => d.TypeCodeNavigation).WithMany(p => p.Tasks)
                .HasForeignKey(d => d.TypeCode)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("task_type_code_fkey");
        });

        modelBuilder.Entity<TaskAcceptedAnswer>(entity =>
        {
            entity.HasKey(e => new { e.TaskId, e.TextValue }).HasName("task_accepted_answer_pkey");

            entity.ToTable("task_accepted_answer", "hanyu");

            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.TextValue).HasColumnName("text_value");

            entity.HasOne(d => d.LearningTask).WithMany(p => p.TaskAcceptedAnswers)
                .HasForeignKey(d => d.TaskId)
                .HasConstraintName("task_accepted_answer_task_id_fkey");
        });

        modelBuilder.Entity<TaskMediaLink>(entity =>
        {
            entity.HasKey(e => new { e.TaskId, e.MediaAssetId }).HasName("task_media_pkey");

            entity.ToTable("task_media", "hanyu");

            entity.HasIndex(e => e.MediaAssetId, "ix_task_media_asset");

            entity.HasIndex(e => new { e.TaskId, e.Position }, "task_media_task_id_position_key").IsUnique();

            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.MediaAssetId).HasColumnName("media_asset_id");
            entity.Property(e => e.Position).HasColumnName("position");

            entity.HasOne(d => d.MediaAsset).WithMany(p => p.TaskMedia)
                .HasForeignKey(d => d.MediaAssetId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("task_media_media_asset_id_fkey");

            entity.HasOne(d => d.LearningTask).WithMany(p => p.TaskMedia)
                .HasForeignKey(d => d.TaskId)
                .HasConstraintName("task_media_task_id_fkey");
        });

        modelBuilder.Entity<TaskOption>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("task_option_pkey");

            entity.ToTable("task_option", "hanyu");

            entity.HasIndex(e => e.MediaAssetId, "ix_option_media").HasFilter("(media_asset_id IS NOT NULL)");

            entity.HasIndex(e => new { e.TaskId, e.Id }, "task_option_task_id_id_key").IsUnique();

            entity.HasIndex(e => new { e.TaskId, e.Position }, "task_option_task_id_position_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.IsCorrect).HasColumnName("is_correct");
            entity.Property(e => e.MediaAssetId).HasColumnName("media_asset_id");
            entity.Property(e => e.Position).HasColumnName("position");
            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.TextValue).HasColumnName("text_value");

            entity.HasOne(d => d.MediaAsset).WithMany(p => p.TaskOptions)
                .HasForeignKey(d => d.MediaAssetId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("task_option_media_asset_id_fkey");

            entity.HasOne(d => d.LearningTask).WithMany(p => p.TaskOptions)
                .HasForeignKey(d => d.TaskId)
                .HasConstraintName("task_option_task_id_fkey");
        });

        modelBuilder.Entity<TaskToken>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("task_token_pkey");

            entity.ToTable("task_token", "hanyu");

            entity.HasIndex(e => new { e.TaskId, e.CorrectPosition }, "task_token_task_id_correct_position_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.CorrectPosition).HasColumnName("correct_position");
            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.TextValue).HasColumnName("text_value");

            entity.HasOne(d => d.LearningTask).WithMany(p => p.TaskTokens)
                .HasForeignKey(d => d.TaskId)
                .HasConstraintName("task_token_task_id_fkey");
        });

        modelBuilder.Entity<TaskType>(entity =>
        {
            entity.HasKey(e => e.Code).HasName("task_type_pkey");

            entity.ToTable("task_type", "hanyu");

            entity.Property(e => e.Code).HasColumnName("code");
            entity.Property(e => e.AnswerKind).HasColumnName("answer_kind");
            entity.Property(e => e.Title).HasColumnName("title");
        });

        modelBuilder.Entity<TestDefinition>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("test_definition_pkey");

            entity.ToTable("test_definition", "hanyu");

            entity.HasIndex(e => new { e.ContentVersionId, e.HskLevelId }, "ix_test_level");

            entity.HasIndex(e => new { e.ContentVersionId, e.StableKey }, "test_definition_content_version_id_stable_key_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.DurationSeconds).HasColumnName("duration_seconds");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.IsActive).HasColumnName("is_active");
            entity.Property(e => e.Kind).HasColumnName("kind");
            entity.Property(e => e.StableKey).HasColumnName("stable_key");
            entity.Property(e => e.Title).HasColumnName("title");

            entity.HasOne(d => d.ContentVersion).WithMany(p => p.TestDefinitions)
                .HasForeignKey(d => d.ContentVersionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("test_definition_content_version_id_fkey");

            entity.HasOne(d => d.HskLevel).WithMany(p => p.TestDefinitions)
                .HasForeignKey(d => d.HskLevelId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("test_definition_hsk_level_id_fkey");
        });

        modelBuilder.Entity<TestSection>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("test_section_pkey");

            entity.ToTable("test_section", "hanyu");

            entity.HasIndex(e => new { e.TestId, e.Code }, "test_section_test_id_code_key").IsUnique();

            entity.HasIndex(e => new { e.TestId, e.Position }, "test_section_test_id_position_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.Code).HasColumnName("code");
            entity.Property(e => e.MaxScore)
                .HasPrecision(8, 2)
                .HasDefaultValue(100m)
                .HasColumnName("max_score");
            entity.Property(e => e.Position).HasColumnName("position");
            entity.Property(e => e.TestId).HasColumnName("test_id");

            entity.HasOne(d => d.Test).WithMany(p => p.TestSections)
                .HasForeignKey(d => d.TestId)
                .HasConstraintName("test_section_test_id_fkey");
        });

        modelBuilder.Entity<TestTask>(entity =>
        {
            entity.HasKey(e => new { e.SectionId, e.TaskId }).HasName("test_task_pkey");

            entity.ToTable("test_task", "hanyu");

            entity.HasIndex(e => new { e.TaskId, e.SectionId }, "ix_test_task_reverse");

            entity.HasIndex(e => new { e.SectionId, e.Position }, "test_task_section_id_position_key").IsUnique();

            entity.Property(e => e.SectionId).HasColumnName("section_id");
            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.PartNumber)
                .HasDefaultValue((short)1)
                .HasColumnName("part_number");
            entity.Property(e => e.Position).HasColumnName("position");
            entity.Property(e => e.Weight)
                .HasPrecision(12, 6)
                .HasDefaultValue(1m)
                .HasColumnName("weight");

            entity.HasOne(d => d.Section).WithMany(p => p.TestTasks)
                .HasForeignKey(d => d.SectionId)
                .HasConstraintName("test_task_section_id_fkey");

            entity.HasOne(d => d.LearningTask).WithMany(p => p.TestTasks)
                .HasForeignKey(d => d.TaskId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("test_task_task_id_fkey");
        });

        modelBuilder.Entity<UserArchive>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("user_archive_pkey");

            entity.ToTable("user_archive", "hanyu");

            entity.HasIndex(e => e.ArchivedBy, "ix_archive_actor");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.ArchivedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("archived_at");
            entity.Property(e => e.ArchivedBy).HasColumnName("archived_by");
            entity.Property(e => e.Reason).HasColumnName("reason");

            entity.HasOne(d => d.ArchivedByNavigation).WithMany(p => p.UserArchiveArchivedByNavigations)
                .HasForeignKey(d => d.ArchivedBy)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("user_archive_archived_by_fkey");

            entity.HasOne(d => d.User).WithOne(p => p.UserArchiveUser)
                .HasForeignKey<UserArchive>(d => d.UserId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("user_archive_user_id_fkey");
        });

        modelBuilder.Entity<UserSetting>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("user_settings_pkey");

            entity.ToTable("user_settings", "hanyu");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.ReminderHour)
                .HasDefaultValue((short)20)
                .HasColumnName("reminder_hour");
            entity.Property(e => e.ReminderMinute).HasColumnName("reminder_minute");
            entity.Property(e => e.RemindersEnabled).HasColumnName("reminders_enabled");
            entity.Property(e => e.Revision).HasColumnName("revision");
            entity.Property(e => e.TargetLevel).HasColumnName("target_level");
            entity.Property(e => e.TimeZone)
                .HasDefaultValueSql("'Europe/Moscow'::text")
                .HasColumnName("time_zone");

            entity.HasOne(d => d.TargetLevelNavigation).WithMany(p => p.UserSettings)
                .HasForeignKey(d => d.TargetLevel)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("user_settings_target_level_fkey");

            entity.HasOne(d => d.User).WithOne(p => p.UserSetting)
                .HasForeignKey<UserSetting>(d => d.UserId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("user_settings_user_id_fkey");
        });

        modelBuilder.Entity<VLessonProgress>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_lesson_progress", "hanyu");

            entity.Property(e => e.CompletedTasks).HasColumnName("completed_tasks");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.LessonId).HasColumnName("lesson_id");
            entity.Property(e => e.RequiredTasks).HasColumnName("required_tasks");
            entity.Property(e => e.Title).HasColumnName("title");
            entity.Property(e => e.UserId).HasColumnName("user_id");
        });

        modelBuilder.Entity<VMyAttemptHistory>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_my_attempt_history", "hanyu");

            entity.Property(e => e.AttemptId).HasColumnName("attempt_id");
            entity.Property(e => e.CompletedAt).HasColumnName("completed_at");
            entity.Property(e => e.ContentVersion).HasColumnName("content_version");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.CorrectCount).HasColumnName("correct_count");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.LessonId).HasColumnName("lesson_id");
            entity.Property(e => e.MaxScore)
                .HasPrecision(10, 2)
                .HasColumnName("max_score");
            entity.Property(e => e.QuestionCount).HasColumnName("question_count");
            entity.Property(e => e.RecommendedLevel).HasColumnName("recommended_level");
            entity.Property(e => e.RubricVersion).HasColumnName("rubric_version");
            entity.Property(e => e.Score)
                .HasPrecision(10, 2)
                .HasColumnName("score");
            entity.Property(e => e.StartedAt).HasColumnName("started_at");
            entity.Property(e => e.TestId).HasColumnName("test_id");
            entity.Property(e => e.TestKind).HasColumnName("test_kind");
            entity.Property(e => e.Title).HasColumnName("title");
            entity.Property(e => e.UserId).HasColumnName("user_id");
        });

        modelBuilder.Entity<VMyExerciseHistory>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_my_exercise_history", "hanyu");

            entity.Property(e => e.CompletedAt).HasColumnName("completed_at");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.IsCorrect).HasColumnName("is_correct");
            entity.Property(e => e.IsSkipped).HasColumnName("is_skipped");
            entity.Property(e => e.LessonId).HasColumnName("lesson_id");
            entity.Property(e => e.SelectedOptionId).HasColumnName("selected_option_id");
            entity.Property(e => e.StartedAt).HasColumnName("started_at");
            entity.Property(e => e.TaskId).HasColumnName("task_id");
            entity.Property(e => e.TextAnswer).HasColumnName("text_answer");
            entity.Property(e => e.UserId).HasColumnName("user_id");
        });

        modelBuilder.Entity<VMyLessonProgress>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_my_lesson_progress", "hanyu");

            entity.Property(e => e.CompletedTasks).HasColumnName("completed_tasks");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.IsCompleted).HasColumnName("is_completed");
            entity.Property(e => e.LessonId).HasColumnName("lesson_id");
            entity.Property(e => e.RequiredTasks).HasColumnName("required_tasks");
            entity.Property(e => e.Title).HasColumnName("title");
            entity.Property(e => e.UserId).HasColumnName("user_id");
        });

        modelBuilder.Entity<VMySrsQueue>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_my_srs_queue", "hanyu");

            entity.Property(e => e.DueAt).HasColumnName("due_at");
            entity.Property(e => e.EaseFactor)
                .HasPrecision(6, 3)
                .HasColumnName("ease_factor");
            entity.Property(e => e.IntervalDays)
                .HasPrecision(12, 6)
                .HasColumnName("interval_days");
            entity.Property(e => e.ItemId).HasColumnName("item_id");
            entity.Property(e => e.Kind).HasColumnName("kind");
            entity.Property(e => e.LastReviewedAt).HasColumnName("last_reviewed_at");
            entity.Property(e => e.ReviewCount).HasColumnName("review_count");
            entity.Property(e => e.Revision).HasColumnName("revision");
            entity.Property(e => e.StableKey).HasColumnName("stable_key");
            entity.Property(e => e.SuccessfulReviews).HasColumnName("successful_reviews");
            entity.Property(e => e.UserId).HasColumnName("user_id");
        });

        modelBuilder.Entity<VMyStatistic>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_my_statistics", "hanyu");

            entity.Property(e => e.CompletedAttempts).HasColumnName("completed_attempts");
            entity.Property(e => e.CompletedExercises).HasColumnName("completed_exercises");
            entity.Property(e => e.CompletedLessons).HasColumnName("completed_lessons");
            entity.Property(e => e.CompletedReviews).HasColumnName("completed_reviews");
            entity.Property(e => e.DueReviews).HasColumnName("due_reviews");
            entity.Property(e => e.LearningCharacters).HasColumnName("learning_characters");
            entity.Property(e => e.LearningWords).HasColumnName("learning_words");
            entity.Property(e => e.UserId).HasColumnName("user_id");
        });

        modelBuilder.Entity<VTaskDifficulty>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_task_difficulty", "hanyu");

            entity.Property(e => e.Answers).HasColumnName("answers");
            entity.Property(e => e.ErrorPercent).HasColumnName("error_percent");
            entity.Property(e => e.Errors).HasColumnName("errors");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.Prompt).HasColumnName("prompt");
            entity.Property(e => e.Skill).HasColumnName("skill");
            entity.Property(e => e.TaskId).HasColumnName("task_id");
        });

        modelBuilder.Entity<Word>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("word_pkey");

            entity.ToTable("word", "hanyu");

            entity.HasIndex(e => e.AudioAssetId, "ix_word_audio").HasFilter("(audio_asset_id IS NOT NULL)");

            entity.HasIndex(e => e.Hanzi, "ix_word_hanzi").HasOperators(new[] { "text_pattern_ops" });

            entity.HasIndex(e => e.ItemId, "ix_word_item");

            entity.HasIndex(e => new { e.ContentVersionId, e.HskLevelId }, "ix_word_level");

            entity.HasIndex(e => new { e.ContentVersionId, e.ItemId }, "word_content_version_id_item_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.AudioAssetId).HasColumnName("audio_asset_id");
            entity.Property(e => e.ContentVersionId).HasColumnName("content_version_id");
            entity.Property(e => e.Hanzi).HasColumnName("hanzi");
            entity.Property(e => e.HskLevelId).HasColumnName("hsk_level_id");
            entity.Property(e => e.ItemId).HasColumnName("item_id");
            entity.Property(e => e.Pinyin).HasColumnName("pinyin");
            entity.Property(e => e.Translation).HasColumnName("translation");

            entity.HasOne(d => d.AudioAsset).WithMany(p => p.Words)
                .HasForeignKey(d => d.AudioAssetId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("word_audio_asset_id_fkey");

            entity.HasOne(d => d.ContentVersion).WithMany(p => p.Words)
                .HasForeignKey(d => d.ContentVersionId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("word_content_version_id_fkey");

            entity.HasOne(d => d.HskLevel).WithMany(p => p.Words)
                .HasForeignKey(d => d.HskLevelId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("word_hsk_level_id_fkey");

            entity.HasOne(d => d.Item).WithMany(p => p.Words)
                .HasForeignKey(d => d.ItemId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("word_item_id_fkey");

            entity.HasMany(d => d.CategoryCodes).WithMany(p => p.Words)
                .UsingEntity<Dictionary<string, object>>(
                    "WordCategoryLink",
                    r => r.HasOne<WordCategory>().WithMany()
                        .HasForeignKey("CategoryCode")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("word_category_link_category_code_fkey"),
                    l => l.HasOne<Word>().WithMany()
                        .HasForeignKey("WordId")
                        .HasConstraintName("word_category_link_word_id_fkey"),
                    j =>
                    {
                        j.HasKey("WordId", "CategoryCode").HasName("word_category_link_pkey");
                        j.ToTable("word_category_link", "hanyu");
                        j.HasIndex(new[] { "CategoryCode", "WordId" }, "ix_category_reverse");
                        j.IndexerProperty<Guid>("WordId").HasColumnName("word_id");
                        j.IndexerProperty<string>("CategoryCode").HasColumnName("category_code");
                    });
        });

        modelBuilder.Entity<WordCategory>(entity =>
        {
            entity.HasKey(e => e.Code).HasName("word_category_pkey");

            entity.ToTable("word_category", "hanyu");

            entity.HasIndex(e => e.Title, "word_category_title_key").IsUnique();

            entity.Property(e => e.Code).HasColumnName("code");
            entity.Property(e => e.Title).HasColumnName("title");
        });

        modelBuilder.Entity<WordCharacter>(entity =>
        {
            entity.HasKey(e => new { e.WordId, e.Position }).HasName("word_character_pkey");

            entity.ToTable("word_character", "hanyu");

            entity.HasIndex(e => new { e.CharacterId, e.WordId }, "ix_word_character_reverse");

            entity.Property(e => e.WordId).HasColumnName("word_id");
            entity.Property(e => e.Position).HasColumnName("position");
            entity.Property(e => e.CharacterId).HasColumnName("character_id");

            entity.HasOne(d => d.Character).WithMany(p => p.WordCharacters)
                .HasForeignKey(d => d.CharacterId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("word_character_character_id_fkey");

            entity.HasOne(d => d.Word).WithMany(p => p.WordCharacters)
                .HasForeignKey(d => d.WordId)
                .HasConstraintName("word_character_word_id_fkey");
        });

        modelBuilder.Entity<WordExample>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("word_example_pkey");

            entity.ToTable("word_example", "hanyu");

            entity.HasIndex(e => new { e.WordId, e.Position }, "word_example_word_id_position_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("gen_random_uuid()")
                .HasColumnName("id");
            entity.Property(e => e.Hanzi).HasColumnName("hanzi");
            entity.Property(e => e.Pinyin).HasColumnName("pinyin");
            entity.Property(e => e.Position).HasColumnName("position");
            entity.Property(e => e.Translation).HasColumnName("translation");
            entity.Property(e => e.WordId).HasColumnName("word_id");

            entity.HasOne(d => d.Word).WithMany(p => p.WordExamples)
                .HasForeignKey(d => d.WordId)
                .HasConstraintName("word_example_word_id_fkey");
        });

        modelBuilder.Entity<WordMediaLink>(entity =>
        {
            entity.HasKey(e => new { e.WordId, e.MediaAssetId }).HasName("word_media_pkey");

            entity.ToTable("word_media", "hanyu");

            entity.HasIndex(e => e.MediaAssetId, "ix_word_media_asset");

            entity.HasIndex(e => new { e.WordId, e.Position }, "word_media_word_id_position_key").IsUnique();

            entity.Property(e => e.WordId).HasColumnName("word_id");
            entity.Property(e => e.MediaAssetId).HasColumnName("media_asset_id");
            entity.Property(e => e.Position).HasColumnName("position");

            entity.HasOne(d => d.MediaAsset).WithMany(p => p.WordMedia)
                .HasForeignKey(d => d.MediaAssetId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("word_media_media_asset_id_fkey");

            entity.HasOne(d => d.Word).WithMany(p => p.WordMedia)
                .HasForeignKey(d => d.WordId)
                .HasConstraintName("word_media_word_id_fkey");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
