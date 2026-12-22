using System;
using HanYuKaoShi.Database.Storage;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;
using Npgsql.EntityFrameworkCore.PostgreSQL.Metadata;

#nullable disable

namespace HanYuKaoShi.Database.Storage.Migrations
{
    [DbContext(typeof(HanYuDbContext))]
    [Migration("20261206000400_CompleteContentIntegrity")]
    partial class CompleteContentIntegrity
    {
        protected override void BuildTargetModel(ModelBuilder modelBuilder)
        {
#pragma warning disable 612, 618
            modelBuilder
                .HasAnnotation("ProductVersion", "10.0.15")
                .HasAnnotation("Relational:MaxIdentifierLength", 63);

            NpgsqlModelBuilderExtensions.UseIdentityByDefaultColumns(modelBuilder);

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AppRole", b =>
                {
                    b.Property<string>("Code")
                        .HasColumnType("text")
                        .HasColumnName("code");

                    b.Property<string>("Title")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("title");

                    b.HasKey("Code")
                        .HasName("app_role_pkey");

                    b.ToTable("app_role", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AppUser", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<DateTime>("CreatedAt")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("created_at")
                        .HasDefaultValueSql("now()");

                    b.Property<string>("DisplayName")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("display_name");

                    b.Property<string>("Email")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("email");

                    b.Property<string>("PasswordHash")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("password_hash");

                    b.Property<string>("RoleCode")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("role_code");

                    b.Property<string>("Status")
                        .IsRequired()
                        .ValueGeneratedOnAdd()
                        .HasColumnType("text")
                        .HasColumnName("status")
                        .HasDefaultValueSql("'active'::text");

                    b.HasKey("Id")
                        .HasName("app_user_pkey");

                    b.HasIndex(new[] { "Email" }, "app_user_email_key")
                        .IsUnique();

                    b.HasIndex(new[] { "RoleCode" }, "ix_app_user_role");

                    b.ToTable("app_user", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AttemptAnswer", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<DateTime>("AnsweredAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("answered_at");

                    b.Property<Guid>("AttemptId")
                        .HasColumnType("uuid")
                        .HasColumnName("attempt_id");

                    b.Property<bool>("IsCorrect")
                        .HasColumnType("boolean")
                        .HasColumnName("is_correct");

                    b.Property<bool>("IsSkipped")
                        .HasColumnType("boolean")
                        .HasColumnName("is_skipped");

                    b.Property<Guid?>("SelectedOptionId")
                        .HasColumnType("uuid")
                        .HasColumnName("selected_option_id");

                    b.Property<Guid>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<string>("TextAnswer")
                        .HasColumnType("text")
                        .HasColumnName("text_answer");

                    b.HasKey("Id")
                        .HasName("attempt_answer_pkey");

                    b.HasIndex(new[] { "AttemptId", "TaskId" }, "attempt_answer_attempt_id_task_id_key")
                        .IsUnique();

                    b.HasIndex(new[] { "TaskId", "SelectedOptionId" }, "ix_answer_option")
                        .HasFilter("(selected_option_id IS NOT NULL)");

                    b.HasIndex(new[] { "TaskId" }, "ix_answer_task");

                    b.ToTable("attempt_answer", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AttemptResult", b =>
                {
                    b.Property<Guid>("AttemptId")
                        .HasColumnType("uuid")
                        .HasColumnName("attempt_id");

                    b.Property<DateTime>("CalculatedAt")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("calculated_at")
                        .HasDefaultValueSql("now()");

                    b.Property<int>("CorrectCount")
                        .HasColumnType("integer")
                        .HasColumnName("correct_count");

                    b.Property<decimal>("MaxScore")
                        .HasPrecision(10, 2)
                        .HasColumnType("numeric(10,2)")
                        .HasColumnName("max_score");

                    b.Property<int>("QuestionCount")
                        .HasColumnType("integer")
                        .HasColumnName("question_count");

                    b.Property<short?>("RecommendedLevel")
                        .HasColumnType("smallint")
                        .HasColumnName("recommended_level");

                    b.Property<string>("RubricVersion")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("rubric_version");

                    b.Property<decimal>("Score")
                        .HasPrecision(10, 2)
                        .HasColumnType("numeric(10,2)")
                        .HasColumnName("score");

                    b.HasKey("AttemptId")
                        .HasName("attempt_result_pkey");

                    b.HasIndex("RecommendedLevel");

                    b.ToTable("attempt_result", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AttemptSectionResult", b =>
                {
                    b.Property<Guid>("AttemptId")
                        .HasColumnType("uuid")
                        .HasColumnName("attempt_id");

                    b.Property<Guid>("SectionId")
                        .HasColumnType("uuid")
                        .HasColumnName("section_id");

                    b.Property<int>("CorrectCount")
                        .HasColumnType("integer")
                        .HasColumnName("correct_count");

                    b.Property<decimal>("MaxScore")
                        .HasPrecision(10, 2)
                        .HasColumnType("numeric(10,2)")
                        .HasColumnName("max_score");

                    b.Property<int>("QuestionCount")
                        .HasColumnType("integer")
                        .HasColumnName("question_count");

                    b.Property<decimal>("Score")
                        .HasPrecision(10, 2)
                        .HasColumnType("numeric(10,2)")
                        .HasColumnName("score");

                    b.HasKey("AttemptId", "SectionId")
                        .HasName("attempt_section_result_pkey");

                    b.HasIndex(new[] { "SectionId" }, "ix_section_result_section");

                    b.ToTable("attempt_section_result", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AuditLog", b =>
                {
                    b.Property<long>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("bigint")
                        .HasColumnName("id");

                    NpgsqlPropertyBuilderExtensions.UseIdentityAlwaysColumn(b.Property<long>("Id"));

                    b.Property<Guid?>("ActorId")
                        .HasColumnType("uuid")
                        .HasColumnName("actor_id");

                    b.Property<string>("DatabaseRole")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("database_role");

                    b.Property<string>("EntityName")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("entity_name");

                    b.Property<DateTime>("OccurredAt")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("occurred_at")
                        .HasDefaultValueSql("now()");

                    b.Property<string>("Operation")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("operation");

                    b.Property<string>("RowKey")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("row_key");

                    b.HasKey("Id")
                        .HasName("audit_log_pkey");

                    b.HasIndex(new[] { "ActorId", "OccurredAt" }, "ix_audit_actor")
                        .IsDescending(false, true);

                    b.HasIndex(new[] { "OccurredAt" }, "ix_audit_date")
                        .IsDescending();

                    b.ToTable("audit_log", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Character", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<Guid?>("AudioAssetId")
                        .HasColumnType("uuid")
                        .HasColumnName("audio_asset_id");

                    b.Property<Guid>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<string>("Hanzi")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("hanzi");

                    b.Property<short>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<Guid>("ItemId")
                        .HasColumnType("uuid")
                        .HasColumnName("item_id");

                    b.Property<string>("Pinyin")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("pinyin");

                    b.Property<Guid?>("StrokesAssetId")
                        .HasColumnType("uuid")
                        .HasColumnName("strokes_asset_id");

                    b.Property<string>("Translation")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("translation");

                    b.HasKey("Id")
                        .HasName("character_pkey");

                    b.HasIndex("HskLevelId");

                    b.HasIndex(new[] { "ContentVersionId", "ItemId" }, "character_content_version_id_item_id_key")
                        .IsUnique();

                    b.HasIndex(new[] { "AudioAssetId" }, "ix_character_audio")
                        .HasFilter("(audio_asset_id IS NOT NULL)");

                    b.HasIndex(new[] { "ItemId" }, "ix_character_item");

                    b.HasIndex(new[] { "ContentVersionId", "HskLevelId" }, "ix_character_level");

                    b.HasIndex(new[] { "StrokesAssetId" }, "ix_character_strokes")
                        .HasFilter("(strokes_asset_id IS NOT NULL)");

                    b.ToTable("character", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.ContentVersion", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<string>("Code")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("code");

                    b.Property<DateTime>("CreatedAt")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("created_at")
                        .HasDefaultValueSql("now()");

                    b.Property<Guid>("CreatedBy")
                        .HasColumnType("uuid")
                        .HasColumnName("created_by");

                    b.Property<string>("Description")
                        .IsRequired()
                        .ValueGeneratedOnAdd()
                        .HasColumnType("text")
                        .HasColumnName("description")
                        .HasDefaultValueSql("''::text");

                    b.Property<string>("FrozenPayload")
                        .HasColumnType("jsonb")
                        .HasColumnName("frozen_payload");

                    b.Property<string>("ManifestSha256")
                        .HasColumnType("text")
                        .HasColumnName("manifest_sha256");

                    b.Property<short>("PackageSchema")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("smallint")
                        .HasDefaultValue((short)2)
                        .HasColumnName("package_schema");

                    b.Property<DateTime?>("PublishedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("published_at");

                    b.Property<string>("Status")
                        .IsRequired()
                        .ValueGeneratedOnAdd()
                        .HasColumnType("text")
                        .HasColumnName("status")
                        .HasDefaultValueSql("'draft'::text");

                    b.HasKey("Id")
                        .HasName("content_version_pkey");

                    b.HasIndex(new[] { "Code" }, "content_version_code_key")
                        .IsUnique();

                    b.HasIndex(new[] { "CreatedBy" }, "ix_content_version_creator");

                    b.HasIndex(new[] { "Status", "PublishedAt" }, "ix_content_version_status")
                        .IsDescending(false, true);

                    b.ToTable("content_version", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.DailyActivityReport", b =>
                {
                    b.Property<DateOnly>("ActivityDate")
                        .HasColumnType("date")
                        .HasColumnName("activity_date");

                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.Property<int>("CompletedAttempts")
                        .HasColumnType("integer")
                        .HasColumnName("completed_attempts");

                    b.Property<int>("CompletedExercises")
                        .HasColumnType("integer")
                        .HasColumnName("completed_exercises");

                    b.Property<int>("CorrectAnswers")
                        .HasColumnType("integer")
                        .HasColumnName("correct_answers");

                    b.Property<DateTime>("RefreshedAt")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("refreshed_at")
                        .HasDefaultValueSql("now()");

                    b.Property<int>("SrsReviews")
                        .HasColumnType("integer")
                        .HasColumnName("srs_reviews");

                    b.Property<int>("TotalAnswers")
                        .HasColumnType("integer")
                        .HasColumnName("total_answers");

                    b.HasKey("ActivityDate", "UserId")
                        .HasName("daily_activity_report_pkey");

                    b.HasIndex(new[] { "UserId", "ActivityDate" }, "ix_daily_report_user")
                        .IsDescending(false, true);

                    b.ToTable("daily_activity_report", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.ExerciseResult", b =>
                {
                    b.Property<Guid>("Id")
                        .HasColumnType("uuid")
                        .HasColumnName("id");

                    b.Property<DateTime>("CompletedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("completed_at");

                    b.Property<Guid>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<bool>("IsCorrect")
                        .HasColumnType("boolean")
                        .HasColumnName("is_correct");

                    b.Property<bool>("IsSkipped")
                        .HasColumnType("boolean")
                        .HasColumnName("is_skipped");

                    b.Property<Guid>("LessonId")
                        .HasColumnType("uuid")
                        .HasColumnName("lesson_id");

                    b.Property<Guid?>("SelectedOptionId")
                        .HasColumnType("uuid")
                        .HasColumnName("selected_option_id");

                    b.Property<DateTime>("StartedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("started_at");

                    b.Property<Guid>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<string>("TextAnswer")
                        .HasColumnType("text")
                        .HasColumnName("text_answer");

                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.HasKey("Id")
                        .HasName("exercise_result_pkey");

                    b.HasIndex(new[] { "LessonId", "TaskId" }, "ix_exercise_lesson_task");

                    b.HasIndex(new[] { "TaskId", "SelectedOptionId" }, "ix_exercise_task_option");

                    b.HasIndex(new[] { "UserId", "CompletedAt" }, "ix_exercise_user_date")
                        .IsDescending(false, true);

                    b.HasIndex(new[] { "ContentVersionId" }, "ix_exercise_version");

                    b.ToTable("exercise_result", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.HskLevel", b =>
                {
                    b.Property<short>("Id")
                        .HasColumnType("smallint")
                        .HasColumnName("id");

                    b.Property<int>("ListeningCount")
                        .HasColumnType("integer")
                        .HasColumnName("listening_count");

                    b.Property<int>("OfficialSeconds")
                        .HasColumnType("integer")
                        .HasColumnName("official_seconds");

                    b.Property<int>("ReadingCount")
                        .HasColumnType("integer")
                        .HasColumnName("reading_count");

                    b.Property<int>("VocabularyMinimum")
                        .HasColumnType("integer")
                        .HasColumnName("vocabulary_minimum");

                    b.Property<int>("WorkingSeconds")
                        .HasColumnType("integer")
                        .HasColumnName("working_seconds");

                    b.Property<int>("WritingCount")
                        .HasColumnType("integer")
                        .HasColumnName("writing_count");

                    b.HasKey("Id")
                        .HasName("hsk_level_pkey");

                    b.ToTable("hsk_level", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LearningAttempt", b =>
                {
                    b.Property<Guid>("Id")
                        .HasColumnType("uuid")
                        .HasColumnName("id");

                    b.Property<DateTime?>("CompletedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("completed_at");

                    b.Property<Guid>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<DateTime?>("DeadlineAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("deadline_at");

                    b.Property<Guid>("DeviceId")
                        .HasColumnType("uuid")
                        .HasColumnName("device_id");

                    b.Property<Guid?>("LessonId")
                        .HasColumnType("uuid")
                        .HasColumnName("lesson_id");

                    b.Property<DateTime>("StartedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("started_at");

                    b.Property<string>("Status")
                        .IsRequired()
                        .ValueGeneratedOnAdd()
                        .HasColumnType("text")
                        .HasColumnName("status")
                        .HasDefaultValueSql("'in_progress'::text");

                    b.Property<Guid?>("TestId")
                        .HasColumnType("uuid")
                        .HasColumnName("test_id");

                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.HasKey("Id")
                        .HasName("learning_attempt_pkey");

                    b.HasIndex(new[] { "LessonId" }, "ix_attempt_lesson")
                        .HasFilter("(lesson_id IS NOT NULL)");

                    b.HasIndex(new[] { "TestId" }, "ix_attempt_test")
                        .HasFilter("(test_id IS NOT NULL)");

                    b.HasIndex(new[] { "UserId", "CompletedAt" }, "ix_attempt_user_date")
                        .IsDescending(false, true)
                        .HasFilter("(status = 'completed'::text)");

                    b.HasIndex(new[] { "UserId", "Status", "StartedAt" }, "ix_attempt_user_status")
                        .IsDescending(false, false, true);

                    b.HasIndex(new[] { "ContentVersionId" }, "ix_attempt_version");

                    b.ToTable("learning_attempt", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LearningTask", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<Guid>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<string>("Explanation")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("explanation");

                    b.Property<short>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<Guid?>("MediaAssetId")
                        .HasColumnType("uuid")
                        .HasColumnName("media_asset_id");

                    b.Property<string>("Pinyin")
                        .HasColumnType("text")
                        .HasColumnName("pinyin");

                    b.Property<string>("Prompt")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("prompt");

                    b.Property<string>("Skill")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("skill");

                    b.Property<string>("StableKey")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("stable_key");

                    b.Property<string>("TypeCode")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("type_code");

                    b.HasKey("Id")
                        .HasName("task_pkey");

                    b.HasIndex("HskLevelId");

                    b.HasIndex(new[] { "ContentVersionId", "HskLevelId", "Skill" }, "ix_task_level");

                    b.HasIndex(new[] { "MediaAssetId" }, "ix_task_media")
                        .HasFilter("(media_asset_id IS NOT NULL)");

                    b.HasIndex(new[] { "TypeCode" }, "ix_task_type");

                    b.HasIndex(new[] { "ContentVersionId", "StableKey" }, "task_content_version_id_stable_key_key")
                        .IsUnique();

                    b.ToTable("task", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Lesson", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<Guid>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<short>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<bool>("IsEnabled")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("boolean")
                        .HasDefaultValue(true)
                        .HasColumnName("is_enabled");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.Property<string>("StableKey")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("stable_key");

                    b.Property<string>("Theory")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("theory");

                    b.Property<string>("Title")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("title");

                    b.HasKey("Id")
                        .HasName("lesson_pkey");

                    b.HasIndex("HskLevelId");

                    b.HasIndex(new[] { "ContentVersionId", "HskLevelId", "Position" }, "lesson_content_version_id_hsk_level_id_position_key")
                        .IsUnique();

                    b.HasIndex(new[] { "ContentVersionId", "StableKey" }, "lesson_content_version_id_stable_key_key")
                        .IsUnique();

                    b.ToTable("lesson", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LessonTask", b =>
                {
                    b.Property<Guid>("LessonId")
                        .HasColumnType("uuid")
                        .HasColumnName("lesson_id");

                    b.Property<Guid>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.HasKey("LessonId", "TaskId")
                        .HasName("lesson_task_pkey");

                    b.HasIndex(new[] { "TaskId", "LessonId" }, "ix_lesson_task_reverse");

                    b.HasIndex(new[] { "LessonId", "Position" }, "lesson_task_lesson_id_position_key")
                        .IsUnique();

                    b.HasIndex(new[] { "TaskId" }, "uq_lesson_task_owner")
                        .IsUnique();

                    b.ToTable("lesson_task", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LessonWord", b =>
                {
                    b.Property<Guid>("LessonId")
                        .HasColumnType("uuid")
                        .HasColumnName("lesson_id");

                    b.Property<Guid>("WordId")
                        .HasColumnType("uuid")
                        .HasColumnName("word_id");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.HasKey("LessonId", "WordId")
                        .HasName("lesson_word_pkey");

                    b.HasIndex(new[] { "WordId", "LessonId" }, "ix_lesson_word_reverse");

                    b.HasIndex(new[] { "LessonId", "Position" }, "lesson_word_lesson_id_position_key")
                        .IsUnique();

                    b.ToTable("lesson_word", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.MediaAsset", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<string>("Attribution")
                        .IsRequired()
                        .ValueGeneratedOnAdd()
                        .HasColumnType("text")
                        .HasColumnName("attribution")
                        .HasDefaultValueSql("''::text");

                    b.Property<long>("ByteSize")
                        .HasColumnType("bigint")
                        .HasColumnName("byte_size");

                    b.Property<Guid>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<string>("Kind")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("kind");

                    b.Property<string>("License")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("license");

                    b.Property<string>("MimeType")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("mime_type");

                    b.Property<string>("RelativePath")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("relative_path");

                    b.Property<string>("Sha256")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("sha256");

                    b.Property<string>("SourceUrl")
                        .IsRequired()
                        .ValueGeneratedOnAdd()
                        .HasColumnType("text")
                        .HasColumnName("source_url")
                        .HasDefaultValueSql("''::text");

                    b.HasKey("Id")
                        .HasName("media_asset_pkey");

                    b.HasIndex(new[] { "ContentVersionId" }, "ix_media_version");

                    b.HasIndex(new[] { "ContentVersionId", "RelativePath" }, "media_asset_content_version_id_relative_path_key")
                        .IsUnique();

                    b.ToTable("media_asset", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SettingsChange", b =>
                {
                    b.Property<Guid>("Id")
                        .HasColumnType("uuid")
                        .HasColumnName("id");

                    b.Property<DateTime>("ChangedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("changed_at");

                    b.Property<short>("ReminderHour")
                        .HasColumnType("smallint")
                        .HasColumnName("reminder_hour");

                    b.Property<short>("ReminderMinute")
                        .HasColumnType("smallint")
                        .HasColumnName("reminder_minute");

                    b.Property<bool>("RemindersEnabled")
                        .HasColumnType("boolean")
                        .HasColumnName("reminders_enabled");

                    b.Property<int>("RevisionAfter")
                        .HasColumnType("integer")
                        .HasColumnName("revision_after");

                    b.Property<short?>("TargetLevel")
                        .HasColumnType("smallint")
                        .HasColumnName("target_level");

                    b.Property<string>("TimeZone")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("time_zone");

                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.HasKey("Id")
                        .HasName("settings_change_pkey");

                    b.HasIndex(new[] { "TargetLevel" }, "ix_settings_change_level");

                    b.HasIndex(new[] { "UserId", "RevisionAfter" }, "settings_change_user_id_revision_after_key")
                        .IsUnique();

                    b.ToTable("settings_change", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SrsReview", b =>
                {
                    b.Property<Guid>("Id")
                        .HasColumnType("uuid")
                        .HasColumnName("id");

                    b.Property<int>("ExpectedRevision")
                        .HasColumnType("integer")
                        .HasColumnName("expected_revision");

                    b.Property<Guid>("ItemId")
                        .HasColumnType("uuid")
                        .HasColumnName("item_id");

                    b.Property<DateTime>("NextDueAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("next_due_at");

                    b.Property<decimal>("NextEaseFactor")
                        .HasPrecision(6, 3)
                        .HasColumnType("numeric(6,3)")
                        .HasColumnName("next_ease_factor");

                    b.Property<decimal>("NextIntervalDays")
                        .HasPrecision(12, 6)
                        .HasColumnType("numeric(12,6)")
                        .HasColumnName("next_interval_days");

                    b.Property<string>("Rating")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("rating");

                    b.Property<DateTime>("ReviewedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("reviewed_at");

                    b.Property<int>("RevisionAfter")
                        .HasColumnType("integer")
                        .HasColumnName("revision_after");

                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.HasKey("Id")
                        .HasName("srs_review_pkey");

                    b.HasIndex(new[] { "UserId", "ReviewedAt" }, "ix_srs_review_user_date")
                        .IsDescending(false, true);

                    b.HasIndex(new[] { "UserId", "ItemId", "ExpectedRevision" }, "srs_review_user_id_item_id_expected_revision_key")
                        .IsUnique();

                    b.ToTable("srs_review", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SrsState", b =>
                {
                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.Property<Guid>("ItemId")
                        .HasColumnType("uuid")
                        .HasColumnName("item_id");

                    b.Property<DateTime>("DueAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("due_at");

                    b.Property<decimal>("EaseFactor")
                        .ValueGeneratedOnAdd()
                        .HasPrecision(6, 3)
                        .HasColumnType("numeric(6,3)")
                        .HasDefaultValue(2.5m)
                        .HasColumnName("ease_factor");

                    b.Property<decimal>("IntervalDays")
                        .HasPrecision(12, 6)
                        .HasColumnType("numeric(12,6)")
                        .HasColumnName("interval_days");

                    b.Property<DateTime?>("LastReviewedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("last_reviewed_at");

                    b.Property<int>("ReviewCount")
                        .HasColumnType("integer")
                        .HasColumnName("review_count");

                    b.Property<int>("Revision")
                        .HasColumnType("integer")
                        .HasColumnName("revision");

                    b.Property<int>("SuccessfulReviews")
                        .HasColumnType("integer")
                        .HasColumnName("successful_reviews");

                    b.HasKey("UserId", "ItemId")
                        .HasName("srs_state_pkey");

                    b.HasIndex(new[] { "UserId", "DueAt" }, "ix_srs_due");

                    b.HasIndex(new[] { "ItemId" }, "ix_srs_item");

                    b.ToTable("srs_state", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.StudyItem", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<string>("Kind")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("kind");

                    b.Property<string>("StableKey")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("stable_key");

                    b.HasKey("Id")
                        .HasName("study_item_pkey");

                    b.HasIndex(new[] { "StableKey" }, "study_item_stable_key_key")
                        .IsUnique();

                    b.ToTable("study_item", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SyncOperation", b =>
                {
                    b.Property<Guid>("Id")
                        .HasColumnType("uuid")
                        .HasColumnName("id");

                    b.Property<Guid>("DeviceId")
                        .HasColumnType("uuid")
                        .HasColumnName("device_id");

                    b.Property<DateTime>("OccurredAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("occurred_at");

                    b.Property<string>("OperationType")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("operation_type");

                    b.Property<string>("PayloadSha256")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("payload_sha256");

                    b.Property<DateTime>("ReceivedAt")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("received_at")
                        .HasDefaultValueSql("now()");

                    b.Property<string>("Status")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("status");

                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.HasKey("Id")
                        .HasName("sync_operation_pkey");

                    b.HasIndex(new[] { "UserId", "ReceivedAt" }, "ix_sync_user_date")
                        .IsDescending(false, true);

                    b.ToTable("sync_operation", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskAcceptedAnswer", b =>
                {
                    b.Property<Guid>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<string>("TextValue")
                        .HasColumnType("text")
                        .HasColumnName("text_value");

                    b.HasKey("TaskId", "TextValue")
                        .HasName("task_accepted_answer_pkey");

                    b.ToTable("task_accepted_answer", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskMediaLink", b =>
                {
                    b.Property<Guid>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<Guid>("MediaAssetId")
                        .HasColumnType("uuid")
                        .HasColumnName("media_asset_id");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.HasKey("TaskId", "MediaAssetId")
                        .HasName("task_media_pkey");

                    b.HasIndex(new[] { "MediaAssetId" }, "ix_task_media_asset");

                    b.HasIndex(new[] { "TaskId", "Position" }, "task_media_task_id_position_key")
                        .IsUnique();

                    b.ToTable("task_media", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskOption", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<bool>("IsCorrect")
                        .HasColumnType("boolean")
                        .HasColumnName("is_correct");

                    b.Property<Guid?>("MediaAssetId")
                        .HasColumnType("uuid")
                        .HasColumnName("media_asset_id");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.Property<Guid>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<string>("TextValue")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("text_value");

                    b.HasKey("Id")
                        .HasName("task_option_pkey");

                    b.HasIndex(new[] { "MediaAssetId" }, "ix_option_media")
                        .HasFilter("(media_asset_id IS NOT NULL)");

                    b.HasIndex(new[] { "TaskId", "Id" }, "task_option_task_id_id_key")
                        .IsUnique();

                    b.HasIndex(new[] { "TaskId", "Position" }, "task_option_task_id_position_key")
                        .IsUnique();

                    b.ToTable("task_option", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskToken", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<int>("CorrectPosition")
                        .HasColumnType("integer")
                        .HasColumnName("correct_position");

                    b.Property<Guid>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<string>("TextValue")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("text_value");

                    b.HasKey("Id")
                        .HasName("task_token_pkey");

                    b.HasIndex(new[] { "TaskId", "CorrectPosition" }, "task_token_task_id_correct_position_key")
                        .IsUnique();

                    b.ToTable("task_token", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskType", b =>
                {
                    b.Property<string>("Code")
                        .HasColumnType("text")
                        .HasColumnName("code");

                    b.Property<string>("AnswerKind")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("answer_kind");

                    b.Property<string>("Title")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("title");

                    b.HasKey("Code")
                        .HasName("task_type_pkey");

                    b.ToTable("task_type", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TestDefinition", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<Guid>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<int?>("DurationSeconds")
                        .HasColumnType("integer")
                        .HasColumnName("duration_seconds");

                    b.Property<short?>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<bool>("IsActive")
                        .HasColumnType("boolean")
                        .HasColumnName("is_active");

                    b.Property<string>("Kind")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("kind");

                    b.Property<string>("StableKey")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("stable_key");

                    b.Property<string>("Title")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("title");

                    b.HasKey("Id")
                        .HasName("test_definition_pkey");

                    b.HasIndex("HskLevelId");

                    b.HasIndex(new[] { "ContentVersionId", "HskLevelId" }, "ix_test_level");

                    b.HasIndex(new[] { "ContentVersionId", "StableKey" }, "test_definition_content_version_id_stable_key_key")
                        .IsUnique();

                    b.ToTable("test_definition", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TestSection", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<string>("Code")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("code");

                    b.Property<decimal>("MaxScore")
                        .ValueGeneratedOnAdd()
                        .HasPrecision(8, 2)
                        .HasColumnType("numeric(8,2)")
                        .HasDefaultValue(100m)
                        .HasColumnName("max_score");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.Property<Guid>("TestId")
                        .HasColumnType("uuid")
                        .HasColumnName("test_id");

                    b.HasKey("Id")
                        .HasName("test_section_pkey");

                    b.HasIndex(new[] { "TestId", "Code" }, "test_section_test_id_code_key")
                        .IsUnique();

                    b.HasIndex(new[] { "TestId", "Position" }, "test_section_test_id_position_key")
                        .IsUnique();

                    b.ToTable("test_section", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TestTask", b =>
                {
                    b.Property<Guid>("SectionId")
                        .HasColumnType("uuid")
                        .HasColumnName("section_id");

                    b.Property<Guid>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<short>("PartNumber")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("smallint")
                        .HasDefaultValue((short)1)
                        .HasColumnName("part_number");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.Property<decimal>("Weight")
                        .ValueGeneratedOnAdd()
                        .HasPrecision(12, 6)
                        .HasColumnType("numeric(12,6)")
                        .HasDefaultValue(1m)
                        .HasColumnName("weight");

                    b.HasKey("SectionId", "TaskId")
                        .HasName("test_task_pkey");

                    b.HasIndex(new[] { "TaskId", "SectionId" }, "ix_test_task_reverse");

                    b.HasIndex(new[] { "SectionId", "Position" }, "test_task_section_id_position_key")
                        .IsUnique();

                    b.ToTable("test_task", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.UserArchive", b =>
                {
                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.Property<DateTime>("ArchivedAt")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("archived_at")
                        .HasDefaultValueSql("now()");

                    b.Property<Guid>("ArchivedBy")
                        .HasColumnType("uuid")
                        .HasColumnName("archived_by");

                    b.Property<string>("Reason")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("reason");

                    b.HasKey("UserId")
                        .HasName("user_archive_pkey");

                    b.HasIndex(new[] { "ArchivedBy" }, "ix_archive_actor");

                    b.ToTable("user_archive", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.UserSetting", b =>
                {
                    b.Property<Guid>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.Property<short>("ReminderHour")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("smallint")
                        .HasDefaultValue((short)20)
                        .HasColumnName("reminder_hour");

                    b.Property<short>("ReminderMinute")
                        .HasColumnType("smallint")
                        .HasColumnName("reminder_minute");

                    b.Property<bool>("RemindersEnabled")
                        .HasColumnType("boolean")
                        .HasColumnName("reminders_enabled");

                    b.Property<int>("Revision")
                        .HasColumnType("integer")
                        .HasColumnName("revision");

                    b.Property<short?>("TargetLevel")
                        .HasColumnType("smallint")
                        .HasColumnName("target_level");

                    b.Property<string>("TimeZone")
                        .IsRequired()
                        .ValueGeneratedOnAdd()
                        .HasColumnType("text")
                        .HasColumnName("time_zone")
                        .HasDefaultValueSql("'Europe/Moscow'::text");

                    b.HasKey("UserId")
                        .HasName("user_settings_pkey");

                    b.HasIndex("TargetLevel");

                    b.ToTable("user_settings", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.VLessonProgress", b =>
                {
                    b.Property<int?>("CompletedTasks")
                        .HasColumnType("integer")
                        .HasColumnName("completed_tasks");

                    b.Property<Guid?>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<short?>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<Guid?>("LessonId")
                        .HasColumnType("uuid")
                        .HasColumnName("lesson_id");

                    b.Property<int?>("RequiredTasks")
                        .HasColumnType("integer")
                        .HasColumnName("required_tasks");

                    b.Property<string>("Title")
                        .HasColumnType("text")
                        .HasColumnName("title");

                    b.Property<Guid?>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.ToTable((string)null);

                    b.ToView("v_lesson_progress", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.VMyAttemptHistory", b =>
                {
                    b.Property<Guid?>("AttemptId")
                        .HasColumnType("uuid")
                        .HasColumnName("attempt_id");

                    b.Property<DateTime?>("CompletedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("completed_at");

                    b.Property<string>("ContentVersion")
                        .HasColumnType("text")
                        .HasColumnName("content_version");

                    b.Property<Guid?>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<int?>("CorrectCount")
                        .HasColumnType("integer")
                        .HasColumnName("correct_count");

                    b.Property<short?>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<Guid?>("LessonId")
                        .HasColumnType("uuid")
                        .HasColumnName("lesson_id");

                    b.Property<decimal?>("MaxScore")
                        .HasPrecision(10, 2)
                        .HasColumnType("numeric(10,2)")
                        .HasColumnName("max_score");

                    b.Property<int?>("QuestionCount")
                        .HasColumnType("integer")
                        .HasColumnName("question_count");

                    b.Property<short?>("RecommendedLevel")
                        .HasColumnType("smallint")
                        .HasColumnName("recommended_level");

                    b.Property<string>("RubricVersion")
                        .HasColumnType("text")
                        .HasColumnName("rubric_version");

                    b.Property<decimal?>("Score")
                        .HasPrecision(10, 2)
                        .HasColumnType("numeric(10,2)")
                        .HasColumnName("score");

                    b.Property<DateTime?>("StartedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("started_at");

                    b.Property<Guid?>("TestId")
                        .HasColumnType("uuid")
                        .HasColumnName("test_id");

                    b.Property<string>("TestKind")
                        .HasColumnType("text")
                        .HasColumnName("test_kind");

                    b.Property<string>("Title")
                        .HasColumnType("text")
                        .HasColumnName("title");

                    b.Property<Guid?>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.ToTable((string)null);

                    b.ToView("v_my_attempt_history", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.VMyExerciseHistory", b =>
                {
                    b.Property<DateTime?>("CompletedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("completed_at");

                    b.Property<Guid?>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<Guid?>("Id")
                        .HasColumnType("uuid")
                        .HasColumnName("id");

                    b.Property<bool?>("IsCorrect")
                        .HasColumnType("boolean")
                        .HasColumnName("is_correct");

                    b.Property<bool?>("IsSkipped")
                        .HasColumnType("boolean")
                        .HasColumnName("is_skipped");

                    b.Property<Guid?>("LessonId")
                        .HasColumnType("uuid")
                        .HasColumnName("lesson_id");

                    b.Property<Guid?>("SelectedOptionId")
                        .HasColumnType("uuid")
                        .HasColumnName("selected_option_id");

                    b.Property<DateTime?>("StartedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("started_at");

                    b.Property<Guid?>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.Property<string>("TextAnswer")
                        .HasColumnType("text")
                        .HasColumnName("text_answer");

                    b.Property<Guid?>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.ToTable((string)null);

                    b.ToView("v_my_exercise_history", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.VMyLessonProgress", b =>
                {
                    b.Property<int?>("CompletedTasks")
                        .HasColumnType("integer")
                        .HasColumnName("completed_tasks");

                    b.Property<Guid?>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<short?>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<bool?>("IsCompleted")
                        .HasColumnType("boolean")
                        .HasColumnName("is_completed");

                    b.Property<Guid?>("LessonId")
                        .HasColumnType("uuid")
                        .HasColumnName("lesson_id");

                    b.Property<int?>("RequiredTasks")
                        .HasColumnType("integer")
                        .HasColumnName("required_tasks");

                    b.Property<string>("Title")
                        .HasColumnType("text")
                        .HasColumnName("title");

                    b.Property<Guid?>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.ToTable((string)null);

                    b.ToView("v_my_lesson_progress", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.VMySrsQueue", b =>
                {
                    b.Property<DateTime?>("DueAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("due_at");

                    b.Property<decimal?>("EaseFactor")
                        .HasPrecision(6, 3)
                        .HasColumnType("numeric(6,3)")
                        .HasColumnName("ease_factor");

                    b.Property<decimal?>("IntervalDays")
                        .HasPrecision(12, 6)
                        .HasColumnType("numeric(12,6)")
                        .HasColumnName("interval_days");

                    b.Property<Guid?>("ItemId")
                        .HasColumnType("uuid")
                        .HasColumnName("item_id");

                    b.Property<string>("Kind")
                        .HasColumnType("text")
                        .HasColumnName("kind");

                    b.Property<DateTime?>("LastReviewedAt")
                        .HasColumnType("timestamp with time zone")
                        .HasColumnName("last_reviewed_at");

                    b.Property<int?>("ReviewCount")
                        .HasColumnType("integer")
                        .HasColumnName("review_count");

                    b.Property<int?>("Revision")
                        .HasColumnType("integer")
                        .HasColumnName("revision");

                    b.Property<string>("StableKey")
                        .HasColumnType("text")
                        .HasColumnName("stable_key");

                    b.Property<int?>("SuccessfulReviews")
                        .HasColumnType("integer")
                        .HasColumnName("successful_reviews");

                    b.Property<Guid?>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.ToTable((string)null);

                    b.ToView("v_my_srs_queue", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.VMyStatistic", b =>
                {
                    b.Property<long?>("CompletedAttempts")
                        .HasColumnType("bigint")
                        .HasColumnName("completed_attempts");

                    b.Property<long?>("CompletedExercises")
                        .HasColumnType("bigint")
                        .HasColumnName("completed_exercises");

                    b.Property<long?>("CompletedLessons")
                        .HasColumnType("bigint")
                        .HasColumnName("completed_lessons");

                    b.Property<long?>("CompletedReviews")
                        .HasColumnType("bigint")
                        .HasColumnName("completed_reviews");

                    b.Property<long?>("DueReviews")
                        .HasColumnType("bigint")
                        .HasColumnName("due_reviews");

                    b.Property<long?>("LearningCharacters")
                        .HasColumnType("bigint")
                        .HasColumnName("learning_characters");

                    b.Property<long?>("LearningWords")
                        .HasColumnType("bigint")
                        .HasColumnName("learning_words");

                    b.Property<Guid?>("UserId")
                        .HasColumnType("uuid")
                        .HasColumnName("user_id");

                    b.ToTable((string)null);

                    b.ToView("v_my_statistics", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.VTaskDifficulty", b =>
                {
                    b.Property<long?>("Answers")
                        .HasColumnType("bigint")
                        .HasColumnName("answers");

                    b.Property<decimal?>("ErrorPercent")
                        .HasColumnType("numeric")
                        .HasColumnName("error_percent");

                    b.Property<long?>("Errors")
                        .HasColumnType("bigint")
                        .HasColumnName("errors");

                    b.Property<short?>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<string>("Prompt")
                        .HasColumnType("text")
                        .HasColumnName("prompt");

                    b.Property<string>("Skill")
                        .HasColumnType("text")
                        .HasColumnName("skill");

                    b.Property<Guid?>("TaskId")
                        .HasColumnType("uuid")
                        .HasColumnName("task_id");

                    b.ToTable((string)null);

                    b.ToView("v_task_difficulty", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Word", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<Guid?>("AudioAssetId")
                        .HasColumnType("uuid")
                        .HasColumnName("audio_asset_id");

                    b.Property<Guid>("ContentVersionId")
                        .HasColumnType("uuid")
                        .HasColumnName("content_version_id");

                    b.Property<string>("Hanzi")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("hanzi");

                    b.Property<short>("HskLevelId")
                        .HasColumnType("smallint")
                        .HasColumnName("hsk_level_id");

                    b.Property<Guid>("ItemId")
                        .HasColumnType("uuid")
                        .HasColumnName("item_id");

                    b.Property<string>("Pinyin")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("pinyin");

                    b.Property<string>("Translation")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("translation");

                    b.HasKey("Id")
                        .HasName("word_pkey");

                    b.HasIndex("HskLevelId");

                    b.HasIndex(new[] { "AudioAssetId" }, "ix_word_audio")
                        .HasFilter("(audio_asset_id IS NOT NULL)");

                    b.HasIndex(new[] { "Hanzi" }, "ix_word_hanzi");

                    NpgsqlIndexBuilderExtensions.HasOperators(b.HasIndex(new[] { "Hanzi" }, "ix_word_hanzi"), new[] { "text_pattern_ops" });

                    b.HasIndex(new[] { "ItemId" }, "ix_word_item");

                    b.HasIndex(new[] { "ContentVersionId", "HskLevelId" }, "ix_word_level");

                    b.HasIndex(new[] { "ContentVersionId", "ItemId" }, "word_content_version_id_item_id_key")
                        .IsUnique();

                    b.ToTable("word", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.WordCategory", b =>
                {
                    b.Property<string>("Code")
                        .HasColumnType("text")
                        .HasColumnName("code");

                    b.Property<string>("Title")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("title");

                    b.HasKey("Code")
                        .HasName("word_category_pkey");

                    b.HasIndex(new[] { "Title" }, "word_category_title_key")
                        .IsUnique();

                    b.ToTable("word_category", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.WordCharacter", b =>
                {
                    b.Property<Guid>("WordId")
                        .HasColumnType("uuid")
                        .HasColumnName("word_id");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.Property<Guid>("CharacterId")
                        .HasColumnType("uuid")
                        .HasColumnName("character_id");

                    b.HasKey("WordId", "Position")
                        .HasName("word_character_pkey");

                    b.HasIndex(new[] { "CharacterId", "WordId" }, "ix_word_character_reverse");

                    b.ToTable("word_character", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.WordExample", b =>
                {
                    b.Property<Guid>("Id")
                        .ValueGeneratedOnAdd()
                        .HasColumnType("uuid")
                        .HasColumnName("id")
                        .HasDefaultValueSql("gen_random_uuid()");

                    b.Property<string>("Hanzi")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("hanzi");

                    b.Property<string>("Pinyin")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("pinyin");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.Property<string>("Translation")
                        .IsRequired()
                        .HasColumnType("text")
                        .HasColumnName("translation");

                    b.Property<Guid>("WordId")
                        .HasColumnType("uuid")
                        .HasColumnName("word_id");

                    b.HasKey("Id")
                        .HasName("word_example_pkey");

                    b.HasIndex(new[] { "WordId", "Position" }, "word_example_word_id_position_key")
                        .IsUnique();

                    b.ToTable("word_example", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.WordMediaLink", b =>
                {
                    b.Property<Guid>("WordId")
                        .HasColumnType("uuid")
                        .HasColumnName("word_id");

                    b.Property<Guid>("MediaAssetId")
                        .HasColumnType("uuid")
                        .HasColumnName("media_asset_id");

                    b.Property<int>("Position")
                        .HasColumnType("integer")
                        .HasColumnName("position");

                    b.HasKey("WordId", "MediaAssetId")
                        .HasName("word_media_pkey");

                    b.HasIndex(new[] { "MediaAssetId" }, "ix_word_media_asset");

                    b.HasIndex(new[] { "WordId", "Position" }, "word_media_word_id_position_key")
                        .IsUnique();

                    b.ToTable("word_media", "hanyu");
                });

            modelBuilder.Entity("WordCategoryLink", b =>
                {
                    b.Property<Guid>("WordId")
                        .HasColumnType("uuid")
                        .HasColumnName("word_id");

                    b.Property<string>("CategoryCode")
                        .HasColumnType("text")
                        .HasColumnName("category_code");

                    b.HasKey("WordId", "CategoryCode")
                        .HasName("word_category_link_pkey");

                    b.HasIndex(new[] { "CategoryCode", "WordId" }, "ix_category_reverse");

                    b.ToTable("word_category_link", "hanyu");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AppUser", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.AppRole", "RoleCodeNavigation")
                        .WithMany("AppUsers")
                        .HasForeignKey("RoleCode")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("app_user_role_code_fkey");

                    b.Navigation("RoleCodeNavigation");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AttemptAnswer", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.LearningAttempt", "Attempt")
                        .WithMany("AttemptAnswers")
                        .HasForeignKey("AttemptId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("attempt_answer_attempt_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.LearningTask", "LearningTask")
                        .WithMany("AttemptAnswers")
                        .HasForeignKey("TaskId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("attempt_answer_task_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.TaskOption", "TaskOption")
                        .WithMany("AttemptAnswers")
                        .HasForeignKey("TaskId", "SelectedOptionId")
                        .HasPrincipalKey("TaskId", "Id")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("attempt_answer_task_id_selected_option_id_fkey");

                    b.Navigation("Attempt");

                    b.Navigation("LearningTask");

                    b.Navigation("TaskOption");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AttemptResult", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.LearningAttempt", "Attempt")
                        .WithOne("AttemptResult")
                        .HasForeignKey("HanYuKaoShi.Database.Models.AttemptResult", "AttemptId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("attempt_result_attempt_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.HskLevel", "RecommendedLevelNavigation")
                        .WithMany("AttemptResults")
                        .HasForeignKey("RecommendedLevel")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("attempt_result_recommended_level_fkey");

                    b.Navigation("Attempt");

                    b.Navigation("RecommendedLevelNavigation");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AttemptSectionResult", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.AttemptResult", "Attempt")
                        .WithMany("AttemptSectionResults")
                        .HasForeignKey("AttemptId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("attempt_section_result_attempt_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.TestSection", "Section")
                        .WithMany("AttemptSectionResults")
                        .HasForeignKey("SectionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("attempt_section_result_section_id_fkey");

                    b.Navigation("Attempt");

                    b.Navigation("Section");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AuditLog", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "Actor")
                        .WithMany("AuditLogs")
                        .HasForeignKey("ActorId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("audit_log_actor_id_fkey");

                    b.Navigation("Actor");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Character", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.MediaAsset", "AudioAsset")
                        .WithMany("CharacterAudioAssets")
                        .HasForeignKey("AudioAssetId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("character_audio_asset_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.ContentVersion", "ContentVersion")
                        .WithMany("Characters")
                        .HasForeignKey("ContentVersionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("character_content_version_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.HskLevel", "HskLevel")
                        .WithMany("Characters")
                        .HasForeignKey("HskLevelId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("character_hsk_level_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.StudyItem", "Item")
                        .WithMany("Characters")
                        .HasForeignKey("ItemId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("character_item_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.MediaAsset", "StrokesAsset")
                        .WithMany("CharacterStrokesAssets")
                        .HasForeignKey("StrokesAssetId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("character_strokes_asset_id_fkey");

                    b.Navigation("AudioAsset");

                    b.Navigation("ContentVersion");

                    b.Navigation("HskLevel");

                    b.Navigation("Item");

                    b.Navigation("StrokesAsset");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.ContentVersion", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "CreatedByNavigation")
                        .WithMany("ContentVersions")
                        .HasForeignKey("CreatedBy")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("content_version_created_by_fkey");

                    b.Navigation("CreatedByNavigation");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.DailyActivityReport", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "User")
                        .WithMany("DailyActivityReports")
                        .HasForeignKey("UserId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("daily_activity_report_user_id_fkey");

                    b.Navigation("User");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.ExerciseResult", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.ContentVersion", "ContentVersion")
                        .WithMany("ExerciseResults")
                        .HasForeignKey("ContentVersionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("exercise_result_content_version_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.SyncOperation", "IdNavigation")
                        .WithOne("ExerciseResult")
                        .HasForeignKey("HanYuKaoShi.Database.Models.ExerciseResult", "Id")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("exercise_result_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "User")
                        .WithMany("ExerciseResults")
                        .HasForeignKey("UserId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("exercise_result_user_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.LessonTask", "LessonTask")
                        .WithMany("ExerciseResults")
                        .HasForeignKey("LessonId", "TaskId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("exercise_result_lesson_id_task_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.TaskOption", "TaskOption")
                        .WithMany("ExerciseResults")
                        .HasForeignKey("TaskId", "SelectedOptionId")
                        .HasPrincipalKey("TaskId", "Id")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("exercise_result_task_id_selected_option_id_fkey");

                    b.Navigation("ContentVersion");

                    b.Navigation("IdNavigation");

                    b.Navigation("LessonTask");

                    b.Navigation("TaskOption");

                    b.Navigation("User");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LearningAttempt", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.ContentVersion", "ContentVersion")
                        .WithMany("LearningAttempts")
                        .HasForeignKey("ContentVersionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("learning_attempt_content_version_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.Lesson", "Lesson")
                        .WithMany("LearningAttempts")
                        .HasForeignKey("LessonId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("learning_attempt_lesson_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.TestDefinition", "Test")
                        .WithMany("LearningAttempts")
                        .HasForeignKey("TestId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("learning_attempt_test_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "User")
                        .WithMany("LearningAttempts")
                        .HasForeignKey("UserId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("learning_attempt_user_id_fkey");

                    b.Navigation("ContentVersion");

                    b.Navigation("Lesson");

                    b.Navigation("Test");

                    b.Navigation("User");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LearningTask", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.ContentVersion", "ContentVersion")
                        .WithMany("Tasks")
                        .HasForeignKey("ContentVersionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("task_content_version_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.HskLevel", "HskLevel")
                        .WithMany("Tasks")
                        .HasForeignKey("HskLevelId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("task_hsk_level_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.MediaAsset", "MediaAsset")
                        .WithMany("Tasks")
                        .HasForeignKey("MediaAssetId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("task_media_asset_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.TaskType", "TypeCodeNavigation")
                        .WithMany("Tasks")
                        .HasForeignKey("TypeCode")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("task_type_code_fkey");

                    b.Navigation("ContentVersion");

                    b.Navigation("HskLevel");

                    b.Navigation("MediaAsset");

                    b.Navigation("TypeCodeNavigation");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Lesson", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.ContentVersion", "ContentVersion")
                        .WithMany("Lessons")
                        .HasForeignKey("ContentVersionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("lesson_content_version_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.HskLevel", "HskLevel")
                        .WithMany("Lessons")
                        .HasForeignKey("HskLevelId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("lesson_hsk_level_id_fkey");

                    b.Navigation("ContentVersion");

                    b.Navigation("HskLevel");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LessonTask", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.Lesson", "Lesson")
                        .WithMany("LessonTasks")
                        .HasForeignKey("LessonId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("lesson_task_lesson_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.LearningTask", "LearningTask")
                        .WithOne("LessonTask")
                        .HasForeignKey("HanYuKaoShi.Database.Models.LessonTask", "TaskId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("lesson_task_task_id_fkey");

                    b.Navigation("LearningTask");

                    b.Navigation("Lesson");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LessonWord", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.Lesson", "Lesson")
                        .WithMany("LessonWords")
                        .HasForeignKey("LessonId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("lesson_word_lesson_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.Word", "Word")
                        .WithMany("LessonWords")
                        .HasForeignKey("WordId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("lesson_word_word_id_fkey");

                    b.Navigation("Lesson");

                    b.Navigation("Word");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.MediaAsset", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.ContentVersion", "ContentVersion")
                        .WithMany("MediaAssets")
                        .HasForeignKey("ContentVersionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("media_asset_content_version_id_fkey");

                    b.Navigation("ContentVersion");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SettingsChange", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.SyncOperation", "IdNavigation")
                        .WithOne("SettingsChange")
                        .HasForeignKey("HanYuKaoShi.Database.Models.SettingsChange", "Id")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("settings_change_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.HskLevel", "TargetLevelNavigation")
                        .WithMany("SettingsChanges")
                        .HasForeignKey("TargetLevel")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("settings_change_target_level_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "User")
                        .WithMany("SettingsChanges")
                        .HasForeignKey("UserId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("settings_change_user_id_fkey");

                    b.Navigation("IdNavigation");

                    b.Navigation("TargetLevelNavigation");

                    b.Navigation("User");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SrsReview", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.SrsState", "SrsState")
                        .WithMany("SrsReviews")
                        .HasForeignKey("UserId", "ItemId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("srs_review_user_id_item_id_fkey");

                    b.Navigation("SrsState");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SrsState", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.StudyItem", "Item")
                        .WithMany("SrsStates")
                        .HasForeignKey("ItemId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("srs_state_item_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "User")
                        .WithMany("SrsStates")
                        .HasForeignKey("UserId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("srs_state_user_id_fkey");

                    b.Navigation("Item");

                    b.Navigation("User");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SyncOperation", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "User")
                        .WithMany("SyncOperations")
                        .HasForeignKey("UserId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("sync_operation_user_id_fkey");

                    b.Navigation("User");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskAcceptedAnswer", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.LearningTask", "LearningTask")
                        .WithMany("TaskAcceptedAnswers")
                        .HasForeignKey("TaskId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("task_accepted_answer_task_id_fkey");

                    b.Navigation("LearningTask");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskMediaLink", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.MediaAsset", "MediaAsset")
                        .WithMany("TaskMedia")
                        .HasForeignKey("MediaAssetId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("task_media_media_asset_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.LearningTask", "LearningTask")
                        .WithMany("TaskMedia")
                        .HasForeignKey("TaskId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("task_media_task_id_fkey");

                    b.Navigation("LearningTask");

                    b.Navigation("MediaAsset");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskOption", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.MediaAsset", "MediaAsset")
                        .WithMany("TaskOptions")
                        .HasForeignKey("MediaAssetId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("task_option_media_asset_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.LearningTask", "LearningTask")
                        .WithMany("TaskOptions")
                        .HasForeignKey("TaskId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("task_option_task_id_fkey");

                    b.Navigation("LearningTask");

                    b.Navigation("MediaAsset");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskToken", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.LearningTask", "LearningTask")
                        .WithMany("TaskTokens")
                        .HasForeignKey("TaskId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("task_token_task_id_fkey");

                    b.Navigation("LearningTask");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TestDefinition", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.ContentVersion", "ContentVersion")
                        .WithMany("TestDefinitions")
                        .HasForeignKey("ContentVersionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("test_definition_content_version_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.HskLevel", "HskLevel")
                        .WithMany("TestDefinitions")
                        .HasForeignKey("HskLevelId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("test_definition_hsk_level_id_fkey");

                    b.Navigation("ContentVersion");

                    b.Navigation("HskLevel");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TestSection", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.TestDefinition", "Test")
                        .WithMany("TestSections")
                        .HasForeignKey("TestId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("test_section_test_id_fkey");

                    b.Navigation("Test");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TestTask", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.TestSection", "Section")
                        .WithMany("TestTasks")
                        .HasForeignKey("SectionId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("test_task_section_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.LearningTask", "LearningTask")
                        .WithMany("TestTasks")
                        .HasForeignKey("TaskId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("test_task_task_id_fkey");

                    b.Navigation("LearningTask");

                    b.Navigation("Section");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.UserArchive", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "ArchivedByNavigation")
                        .WithMany("UserArchiveArchivedByNavigations")
                        .HasForeignKey("ArchivedBy")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("user_archive_archived_by_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "User")
                        .WithOne("UserArchiveUser")
                        .HasForeignKey("HanYuKaoShi.Database.Models.UserArchive", "UserId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("user_archive_user_id_fkey");

                    b.Navigation("ArchivedByNavigation");

                    b.Navigation("User");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.UserSetting", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.HskLevel", "TargetLevelNavigation")
                        .WithMany("UserSettings")
                        .HasForeignKey("TargetLevel")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("user_settings_target_level_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.AppUser", "User")
                        .WithOne("UserSetting")
                        .HasForeignKey("HanYuKaoShi.Database.Models.UserSetting", "UserId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("user_settings_user_id_fkey");

                    b.Navigation("TargetLevelNavigation");

                    b.Navigation("User");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Word", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.MediaAsset", "AudioAsset")
                        .WithMany("Words")
                        .HasForeignKey("AudioAssetId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .HasConstraintName("word_audio_asset_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.ContentVersion", "ContentVersion")
                        .WithMany("Words")
                        .HasForeignKey("ContentVersionId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("word_content_version_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.HskLevel", "HskLevel")
                        .WithMany("Words")
                        .HasForeignKey("HskLevelId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("word_hsk_level_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.StudyItem", "Item")
                        .WithMany("Words")
                        .HasForeignKey("ItemId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("word_item_id_fkey");

                    b.Navigation("AudioAsset");

                    b.Navigation("ContentVersion");

                    b.Navigation("HskLevel");

                    b.Navigation("Item");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.WordCharacter", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.Character", "Character")
                        .WithMany("WordCharacters")
                        .HasForeignKey("CharacterId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("word_character_character_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.Word", "Word")
                        .WithMany("WordCharacters")
                        .HasForeignKey("WordId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("word_character_word_id_fkey");

                    b.Navigation("Character");

                    b.Navigation("Word");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.WordExample", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.Word", "Word")
                        .WithMany("WordExamples")
                        .HasForeignKey("WordId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("word_example_word_id_fkey");

                    b.Navigation("Word");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.WordMediaLink", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.MediaAsset", "MediaAsset")
                        .WithMany("WordMedia")
                        .HasForeignKey("MediaAssetId")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("word_media_media_asset_id_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.Word", "Word")
                        .WithMany("WordMedia")
                        .HasForeignKey("WordId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("word_media_word_id_fkey");

                    b.Navigation("MediaAsset");

                    b.Navigation("Word");
                });

            modelBuilder.Entity("WordCategoryLink", b =>
                {
                    b.HasOne("HanYuKaoShi.Database.Models.WordCategory", null)
                        .WithMany()
                        .HasForeignKey("CategoryCode")
                        .OnDelete(DeleteBehavior.Restrict)
                        .IsRequired()
                        .HasConstraintName("word_category_link_category_code_fkey");

                    b.HasOne("HanYuKaoShi.Database.Models.Word", null)
                        .WithMany()
                        .HasForeignKey("WordId")
                        .OnDelete(DeleteBehavior.Cascade)
                        .IsRequired()
                        .HasConstraintName("word_category_link_word_id_fkey");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AppRole", b =>
                {
                    b.Navigation("AppUsers");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AppUser", b =>
                {
                    b.Navigation("AuditLogs");

                    b.Navigation("ContentVersions");

                    b.Navigation("DailyActivityReports");

                    b.Navigation("ExerciseResults");

                    b.Navigation("LearningAttempts");

                    b.Navigation("SettingsChanges");

                    b.Navigation("SrsStates");

                    b.Navigation("SyncOperations");

                    b.Navigation("UserArchiveArchivedByNavigations");

                    b.Navigation("UserArchiveUser");

                    b.Navigation("UserSetting");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.AttemptResult", b =>
                {
                    b.Navigation("AttemptSectionResults");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Character", b =>
                {
                    b.Navigation("WordCharacters");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.ContentVersion", b =>
                {
                    b.Navigation("Characters");

                    b.Navigation("ExerciseResults");

                    b.Navigation("LearningAttempts");

                    b.Navigation("Lessons");

                    b.Navigation("MediaAssets");

                    b.Navigation("Tasks");

                    b.Navigation("TestDefinitions");

                    b.Navigation("Words");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.HskLevel", b =>
                {
                    b.Navigation("AttemptResults");

                    b.Navigation("Characters");

                    b.Navigation("Lessons");

                    b.Navigation("SettingsChanges");

                    b.Navigation("Tasks");

                    b.Navigation("TestDefinitions");

                    b.Navigation("UserSettings");

                    b.Navigation("Words");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LearningAttempt", b =>
                {
                    b.Navigation("AttemptAnswers");

                    b.Navigation("AttemptResult");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LearningTask", b =>
                {
                    b.Navigation("AttemptAnswers");

                    b.Navigation("LessonTask");

                    b.Navigation("TaskAcceptedAnswers");

                    b.Navigation("TaskMedia");

                    b.Navigation("TaskOptions");

                    b.Navigation("TaskTokens");

                    b.Navigation("TestTasks");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Lesson", b =>
                {
                    b.Navigation("LearningAttempts");

                    b.Navigation("LessonTasks");

                    b.Navigation("LessonWords");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.LessonTask", b =>
                {
                    b.Navigation("ExerciseResults");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.MediaAsset", b =>
                {
                    b.Navigation("CharacterAudioAssets");

                    b.Navigation("CharacterStrokesAssets");

                    b.Navigation("TaskMedia");

                    b.Navigation("TaskOptions");

                    b.Navigation("Tasks");

                    b.Navigation("WordMedia");

                    b.Navigation("Words");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SrsState", b =>
                {
                    b.Navigation("SrsReviews");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.StudyItem", b =>
                {
                    b.Navigation("Characters");

                    b.Navigation("SrsStates");

                    b.Navigation("Words");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.SyncOperation", b =>
                {
                    b.Navigation("ExerciseResult");

                    b.Navigation("SettingsChange");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskOption", b =>
                {
                    b.Navigation("AttemptAnswers");

                    b.Navigation("ExerciseResults");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TaskType", b =>
                {
                    b.Navigation("Tasks");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TestDefinition", b =>
                {
                    b.Navigation("LearningAttempts");

                    b.Navigation("TestSections");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.TestSection", b =>
                {
                    b.Navigation("AttemptSectionResults");

                    b.Navigation("TestTasks");
                });

            modelBuilder.Entity("HanYuKaoShi.Database.Models.Word", b =>
                {
                    b.Navigation("LessonWords");

                    b.Navigation("WordCharacters");

                    b.Navigation("WordExamples");

                    b.Navigation("WordMedia");
                });
#pragma warning restore 612, 618
        }
    }
}
