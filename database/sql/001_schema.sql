CREATE SCHEMA hanyu AUTHORIZATION hanyu_owner;
REVOKE ALL ON SCHEMA hanyu FROM PUBLIC;
CREATE TABLE hanyu.app_role (
  code text PRIMARY KEY,
  title text NOT NULL CHECK (btrim(title)<>'')
);
CREATE TABLE hanyu.hsk_level (
  id smallint PRIMARY KEY CHECK (id BETWEEN 1 AND 3),
  vocabulary_minimum integer NOT NULL CHECK (vocabulary_minimum>0),
  listening_count integer NOT NULL CHECK (listening_count>0),
  reading_count integer NOT NULL CHECK (reading_count>0),
  writing_count integer NOT NULL CHECK (writing_count>=0),
  official_seconds integer NOT NULL CHECK (official_seconds>300),
  working_seconds integer NOT NULL CHECK (working_seconds>0),
  CHECK (working_seconds=official_seconds-300)
);
CREATE TABLE hanyu.app_user (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL UNIQUE CHECK (email=lower(btrim(email)) AND position('@' IN email)>1),
  password_hash text NOT NULL CHECK (length(password_hash)>=40),
  display_name text NOT NULL CHECK (btrim(display_name)<>''),
  role_code text NOT NULL REFERENCES hanyu.app_role(code) ON DELETE RESTRICT,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','archived')),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE hanyu.user_settings (
  user_id uuid PRIMARY KEY REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  target_level smallint REFERENCES hanyu.hsk_level(id) ON DELETE RESTRICT,
  reminders_enabled boolean NOT NULL DEFAULT false,
  reminder_hour smallint NOT NULL DEFAULT 20 CHECK (reminder_hour BETWEEN 0 AND 23),
  reminder_minute smallint NOT NULL DEFAULT 0 CHECK (reminder_minute BETWEEN 0 AND 59),
  time_zone text NOT NULL DEFAULT 'Europe/Moscow'
);
CREATE TABLE hanyu.content_version (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE CHECK (btrim(code)<>''),
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','published','archived')),
  created_by uuid NOT NULL REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  published_at timestamptz,
  manifest_sha256 text CHECK (manifest_sha256 ~ '^[0-9a-f]{64}$'),
  description text NOT NULL DEFAULT '',
  CHECK ((status='draft' AND published_at IS NULL AND manifest_sha256 IS NULL) OR
    (status IN ('published','archived') AND published_at IS NOT NULL AND manifest_sha256 IS NOT NULL))
);
CREATE TABLE hanyu.media_asset (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  content_version_id uuid NOT NULL REFERENCES hanyu.content_version(id) ON DELETE RESTRICT,
  relative_path text NOT NULL CHECK (relative_path<>'' AND relative_path !~ '(^/|\\|(^|/)\.\.(/|$))'),
  kind text NOT NULL CHECK (kind IN ('audio','image','strokes')),
  mime_type text NOT NULL CHECK (btrim(mime_type)<>''),
  sha256 text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
  byte_size bigint NOT NULL CHECK (byte_size>0),
  source_url text NOT NULL DEFAULT '',
  license text NOT NULL CHECK (btrim(license)<>''),
  attribution text NOT NULL DEFAULT '',
  UNIQUE (content_version_id,relative_path)
);
CREATE TABLE hanyu.study_item (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  stable_key text NOT NULL UNIQUE CHECK (btrim(stable_key)<>''),
  kind text NOT NULL CHECK (kind IN ('word','character'))
);
CREATE TABLE hanyu.word (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  content_version_id uuid NOT NULL REFERENCES hanyu.content_version(id) ON DELETE RESTRICT,
  item_id uuid NOT NULL REFERENCES hanyu.study_item(id) ON DELETE RESTRICT,
  hsk_level_id smallint NOT NULL REFERENCES hanyu.hsk_level(id) ON DELETE RESTRICT,
  hanzi text NOT NULL CHECK (btrim(hanzi)<>''),
  pinyin text NOT NULL CHECK (btrim(pinyin)<>''),
  translation text NOT NULL CHECK (btrim(translation)<>''),
  audio_asset_id uuid REFERENCES hanyu.media_asset(id) ON DELETE RESTRICT,
  UNIQUE (content_version_id,item_id)
);
CREATE TABLE hanyu.word_category (
  code text PRIMARY KEY,
  title text NOT NULL UNIQUE
);
CREATE TABLE hanyu.word_category_link (
  word_id uuid NOT NULL REFERENCES hanyu.word(id) ON DELETE CASCADE,
  category_code text NOT NULL REFERENCES hanyu.word_category(code) ON DELETE RESTRICT,
  PRIMARY KEY (word_id,category_code)
);
CREATE TABLE hanyu.word_example (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  word_id uuid NOT NULL REFERENCES hanyu.word(id) ON DELETE CASCADE,
  position integer NOT NULL CHECK (position>=0),
  hanzi text NOT NULL CHECK (btrim(hanzi)<>''),
  pinyin text NOT NULL CHECK (btrim(pinyin)<>''),
  translation text NOT NULL CHECK (btrim(translation)<>''),
  UNIQUE (word_id,position)
);
CREATE TABLE hanyu.character (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  content_version_id uuid NOT NULL REFERENCES hanyu.content_version(id) ON DELETE RESTRICT,
  item_id uuid NOT NULL REFERENCES hanyu.study_item(id) ON DELETE RESTRICT,
  hsk_level_id smallint NOT NULL REFERENCES hanyu.hsk_level(id) ON DELETE RESTRICT,
  hanzi text NOT NULL CHECK (char_length(hanzi)=1),
  pinyin text NOT NULL CHECK (btrim(pinyin)<>''),
  translation text NOT NULL CHECK (btrim(translation)<>''),
  audio_asset_id uuid REFERENCES hanyu.media_asset(id) ON DELETE RESTRICT,
  strokes_asset_id uuid REFERENCES hanyu.media_asset(id) ON DELETE RESTRICT,
  UNIQUE (content_version_id,item_id)
);
CREATE TABLE hanyu.word_character (
  word_id uuid NOT NULL REFERENCES hanyu.word(id) ON DELETE CASCADE,
  position integer NOT NULL CHECK (position>=0),
  character_id uuid NOT NULL REFERENCES hanyu.character(id) ON DELETE RESTRICT,
  PRIMARY KEY (word_id,position)
);
CREATE TABLE hanyu.lesson (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  content_version_id uuid NOT NULL REFERENCES hanyu.content_version(id) ON DELETE RESTRICT,
  stable_key text NOT NULL,
  hsk_level_id smallint NOT NULL REFERENCES hanyu.hsk_level(id) ON DELETE RESTRICT,
  title text NOT NULL CHECK (btrim(title)<>''),
  theory text NOT NULL CHECK (btrim(theory)<>''),
  position integer NOT NULL CHECK (position>=0),
  is_enabled boolean NOT NULL DEFAULT true,
  UNIQUE (content_version_id,stable_key),
  UNIQUE (content_version_id,hsk_level_id,position)
);
CREATE TABLE hanyu.lesson_word (
  lesson_id uuid NOT NULL REFERENCES hanyu.lesson(id) ON DELETE CASCADE,
  word_id uuid NOT NULL REFERENCES hanyu.word(id) ON DELETE RESTRICT,
  position integer NOT NULL CHECK (position>=0),
  PRIMARY KEY (lesson_id,word_id),
  UNIQUE (lesson_id,position)
);
CREATE TABLE hanyu.task_type (
  code text PRIMARY KEY,
  title text NOT NULL,
  answer_kind text NOT NULL CHECK (answer_kind IN ('choice','sentence','text'))
);
CREATE TABLE hanyu.task (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  content_version_id uuid NOT NULL REFERENCES hanyu.content_version(id) ON DELETE RESTRICT,
  stable_key text NOT NULL,
  hsk_level_id smallint NOT NULL REFERENCES hanyu.hsk_level(id) ON DELETE RESTRICT,
  type_code text NOT NULL REFERENCES hanyu.task_type(code) ON DELETE RESTRICT,
  skill text NOT NULL CHECK (skill IN ('vocabulary','grammar','listening','reading','writing')),
  prompt text NOT NULL CHECK (btrim(prompt)<>''),
  pinyin text,
  explanation text NOT NULL CHECK (btrim(explanation)<>''),
  media_asset_id uuid REFERENCES hanyu.media_asset(id) ON DELETE RESTRICT,
  UNIQUE (content_version_id,stable_key)
);
CREATE TABLE hanyu.task_option (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  task_id uuid NOT NULL REFERENCES hanyu.task(id) ON DELETE CASCADE,
  position integer NOT NULL CHECK (position>=0),
  text_value text NOT NULL CHECK (btrim(text_value)<>''),
  media_asset_id uuid REFERENCES hanyu.media_asset(id) ON DELETE RESTRICT,
  is_correct boolean NOT NULL DEFAULT false,
  UNIQUE (task_id,position),
  UNIQUE (task_id,id)
);
CREATE TABLE hanyu.task_token (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  task_id uuid NOT NULL REFERENCES hanyu.task(id) ON DELETE CASCADE,
  correct_position integer NOT NULL CHECK (correct_position>=0),
  text_value text NOT NULL CHECK (btrim(text_value)<>''),
  UNIQUE (task_id,correct_position)
);
CREATE TABLE hanyu.task_accepted_answer (
  task_id uuid NOT NULL REFERENCES hanyu.task(id) ON DELETE CASCADE,
  text_value text NOT NULL CHECK (btrim(text_value)<>''),
  PRIMARY KEY (task_id,text_value)
);
CREATE TABLE hanyu.lesson_task (
  lesson_id uuid NOT NULL REFERENCES hanyu.lesson(id) ON DELETE CASCADE,
  task_id uuid NOT NULL REFERENCES hanyu.task(id) ON DELETE RESTRICT,
  position integer NOT NULL CHECK (position>=0),
  PRIMARY KEY (lesson_id,task_id),
  UNIQUE (lesson_id,position)
);
CREATE TABLE hanyu.test_definition (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  content_version_id uuid NOT NULL REFERENCES hanyu.content_version(id) ON DELETE RESTRICT,
  stable_key text NOT NULL,
  kind text NOT NULL CHECK (kind IN ('mock','diagnostic')),
  hsk_level_id smallint REFERENCES hanyu.hsk_level(id) ON DELETE RESTRICT,
  title text NOT NULL CHECK (btrim(title)<>''),
  duration_seconds integer CHECK (duration_seconds>0),
  is_active boolean NOT NULL DEFAULT false,
  CHECK ((kind='mock' AND hsk_level_id IS NOT NULL AND duration_seconds IS NOT NULL) OR
    (kind='diagnostic' AND hsk_level_id IS NULL AND duration_seconds IS NULL)),
  UNIQUE (content_version_id,stable_key)
);
CREATE TABLE hanyu.test_section (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  test_id uuid NOT NULL REFERENCES hanyu.test_definition(id) ON DELETE CASCADE,
  code text NOT NULL CHECK (code IN ('vocabulary','grammar','listening','reading','writing')),
  position integer NOT NULL CHECK (position>=0),
  max_score numeric(8,2) NOT NULL DEFAULT 100 CHECK (max_score>0),
  UNIQUE (test_id,code),
  UNIQUE (test_id,position)
);
CREATE TABLE hanyu.test_task (
  section_id uuid NOT NULL REFERENCES hanyu.test_section(id) ON DELETE CASCADE,
  task_id uuid NOT NULL REFERENCES hanyu.task(id) ON DELETE RESTRICT,
  position integer NOT NULL CHECK (position>=0),
  weight numeric(12,6) NOT NULL DEFAULT 1 CHECK (weight>0),
  part_number smallint NOT NULL DEFAULT 1 CHECK (part_number>0),
  PRIMARY KEY (section_id,task_id),
  UNIQUE (section_id,position)
);
CREATE TABLE hanyu.learning_attempt (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  content_version_id uuid NOT NULL REFERENCES hanyu.content_version(id) ON DELETE RESTRICT,
  lesson_id uuid REFERENCES hanyu.lesson(id) ON DELETE RESTRICT,
  test_id uuid REFERENCES hanyu.test_definition(id) ON DELETE RESTRICT,
  device_id uuid NOT NULL,
  status text NOT NULL DEFAULT 'in_progress' CHECK (status IN ('in_progress','completed','cancelled')),
  started_at timestamptz NOT NULL,
  deadline_at timestamptz,
  completed_at timestamptz,
  CHECK (num_nonnulls(lesson_id,test_id)=1),
  CHECK (deadline_at IS NULL OR deadline_at>=started_at),
  CHECK ((status='completed' AND completed_at IS NOT NULL AND completed_at>=started_at) OR
    (status IN ('in_progress','cancelled') AND completed_at IS NULL))
);
CREATE TABLE hanyu.attempt_answer (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL REFERENCES hanyu.learning_attempt(id) ON DELETE RESTRICT,
  task_id uuid NOT NULL REFERENCES hanyu.task(id) ON DELETE RESTRICT,
  selected_option_id uuid,
  text_answer text,
  is_skipped boolean NOT NULL DEFAULT false,
  is_correct boolean NOT NULL,
  answered_at timestamptz NOT NULL,
  UNIQUE (attempt_id,task_id),
  FOREIGN KEY (task_id,selected_option_id) REFERENCES hanyu.task_option(task_id,id) ON DELETE RESTRICT,
  CHECK ((is_skipped AND selected_option_id IS NULL AND text_answer IS NULL AND NOT is_correct) OR
    (NOT is_skipped AND num_nonnulls(selected_option_id,text_answer)=1))
);
CREATE TABLE hanyu.attempt_result (
  attempt_id uuid PRIMARY KEY REFERENCES hanyu.learning_attempt(id) ON DELETE RESTRICT,
  correct_count integer NOT NULL CHECK (correct_count>=0),
  question_count integer NOT NULL CHECK (question_count>0 AND question_count>=correct_count),
  score numeric(10,2) NOT NULL CHECK (score>=0),
  max_score numeric(10,2) NOT NULL CHECK (max_score>0 AND max_score>=score),
  recommended_level smallint REFERENCES hanyu.hsk_level(id) ON DELETE RESTRICT,
  rubric_version text NOT NULL CHECK (btrim(rubric_version)<>''),
  calculated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE hanyu.attempt_section_result (
  attempt_id uuid NOT NULL REFERENCES hanyu.attempt_result(attempt_id) ON DELETE RESTRICT,
  section_id uuid NOT NULL REFERENCES hanyu.test_section(id) ON DELETE RESTRICT,
  correct_count integer NOT NULL CHECK (correct_count>=0),
  question_count integer NOT NULL CHECK (question_count>0 AND question_count>=correct_count),
  score numeric(10,2) NOT NULL CHECK (score>=0),
  max_score numeric(10,2) NOT NULL CHECK (max_score>0 AND score<=max_score),
  PRIMARY KEY (attempt_id,section_id)
);
CREATE TABLE hanyu.srs_state (
  user_id uuid NOT NULL REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  item_id uuid NOT NULL REFERENCES hanyu.study_item(id) ON DELETE RESTRICT,
  due_at timestamptz NOT NULL,
  interval_days numeric(12,6) NOT NULL DEFAULT 0 CHECK (interval_days BETWEEN 0 AND 3650),
  ease_factor numeric(6,3) NOT NULL DEFAULT 2.5 CHECK (ease_factor BETWEEN 1.3 AND 3),
  successful_reviews integer NOT NULL DEFAULT 0 CHECK (successful_reviews>=0),
  review_count integer NOT NULL DEFAULT 0 CHECK (review_count>=successful_reviews),
  revision integer NOT NULL DEFAULT 0 CHECK (revision>=0),
  last_reviewed_at timestamptz,
  PRIMARY KEY (user_id,item_id)
);
CREATE TABLE hanyu.srs_review (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL,
  item_id uuid NOT NULL,
  expected_revision integer NOT NULL CHECK (expected_revision>=0),
  rating text NOT NULL CHECK (rating IN ('again','hard','good','easy')),
  reviewed_at timestamptz NOT NULL,
  next_due_at timestamptz NOT NULL,
  next_interval_days numeric(12,6) NOT NULL,
  next_ease_factor numeric(6,3) NOT NULL,
  revision_after integer NOT NULL CHECK (revision_after=expected_revision+1),
  FOREIGN KEY (user_id,item_id) REFERENCES hanyu.srs_state(user_id,item_id) ON DELETE RESTRICT,
  UNIQUE (user_id,item_id,expected_revision)
);
CREATE TABLE hanyu.sync_operation (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  device_id uuid NOT NULL,
  operation_type text NOT NULL CHECK (operation_type IN ('complete_attempt','srs_review')),
  payload_sha256 text NOT NULL CHECK (payload_sha256 ~ '^[0-9a-f]{64}$'),
  occurred_at timestamptz NOT NULL,
  received_at timestamptz NOT NULL DEFAULT now(),
  status text NOT NULL CHECK (status IN ('processing','confirmed'))
);
CREATE TABLE hanyu.user_archive (
  user_id uuid PRIMARY KEY REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  archived_at timestamptz NOT NULL DEFAULT now(),
  archived_by uuid NOT NULL REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  reason text NOT NULL CHECK (btrim(reason)<>'')
);
CREATE TABLE hanyu.audit_log (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  entity_name text NOT NULL,
  row_key text NOT NULL,
  operation text NOT NULL CHECK (operation IN ('INSERT','UPDATE','DELETE')),
  actor_id uuid REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  database_role text NOT NULL,
  occurred_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE hanyu.daily_activity_report (
  activity_date date NOT NULL,
  user_id uuid NOT NULL REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  completed_attempts integer NOT NULL CHECK (completed_attempts>=0),
  correct_answers integer NOT NULL CHECK (correct_answers>=0),
  total_answers integer NOT NULL CHECK (total_answers>=correct_answers),
  srs_reviews integer NOT NULL CHECK (srs_reviews>=0),
  refreshed_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (activity_date,user_id)
);
CREATE INDEX ix_app_user_role ON hanyu.app_user(role_code);
CREATE INDEX ix_content_version_creator ON hanyu.content_version(created_by);
CREATE INDEX ix_content_version_status ON hanyu.content_version(status,published_at DESC);
CREATE INDEX ix_media_version ON hanyu.media_asset(content_version_id);
CREATE INDEX ix_word_item ON hanyu.word(item_id);
CREATE INDEX ix_word_level ON hanyu.word(content_version_id,hsk_level_id);
CREATE INDEX ix_word_hanzi ON hanyu.word(hanzi text_pattern_ops);
CREATE INDEX ix_word_audio ON hanyu.word(audio_asset_id) WHERE audio_asset_id IS NOT NULL;
CREATE INDEX ix_category_reverse ON hanyu.word_category_link(category_code,word_id);
CREATE INDEX ix_character_item ON hanyu.character(item_id);
CREATE INDEX ix_character_level ON hanyu.character(content_version_id,hsk_level_id);
CREATE INDEX ix_character_audio ON hanyu.character(audio_asset_id) WHERE audio_asset_id IS NOT NULL;
CREATE INDEX ix_character_strokes ON hanyu.character(strokes_asset_id) WHERE strokes_asset_id IS NOT NULL;
CREATE INDEX ix_word_character_reverse ON hanyu.word_character(character_id,word_id);
CREATE INDEX ix_lesson_word_reverse ON hanyu.lesson_word(word_id,lesson_id);
CREATE INDEX ix_task_level ON hanyu.task(content_version_id,hsk_level_id,skill);
CREATE INDEX ix_task_type ON hanyu.task(type_code);
CREATE INDEX ix_task_media ON hanyu.task(media_asset_id) WHERE media_asset_id IS NOT NULL;
CREATE INDEX ix_option_media ON hanyu.task_option(media_asset_id) WHERE media_asset_id IS NOT NULL;
CREATE INDEX ix_lesson_task_reverse ON hanyu.lesson_task(task_id,lesson_id);
CREATE INDEX ix_test_level ON hanyu.test_definition(content_version_id,hsk_level_id);
CREATE INDEX ix_test_task_reverse ON hanyu.test_task(task_id,section_id);
CREATE INDEX ix_attempt_user_date ON hanyu.learning_attempt(user_id,completed_at DESC) WHERE status='completed';
CREATE INDEX ix_attempt_user_status ON hanyu.learning_attempt(user_id,status,started_at DESC);
CREATE INDEX ix_attempt_version ON hanyu.learning_attempt(content_version_id);
CREATE INDEX ix_attempt_lesson ON hanyu.learning_attempt(lesson_id) WHERE lesson_id IS NOT NULL;
CREATE INDEX ix_attempt_test ON hanyu.learning_attempt(test_id) WHERE test_id IS NOT NULL;
CREATE INDEX ix_answer_task ON hanyu.attempt_answer(task_id);
CREATE INDEX ix_answer_option ON hanyu.attempt_answer(task_id,selected_option_id) WHERE selected_option_id IS NOT NULL;
CREATE INDEX ix_section_result_section ON hanyu.attempt_section_result(section_id);
CREATE INDEX ix_srs_item ON hanyu.srs_state(item_id);
CREATE INDEX ix_srs_due ON hanyu.srs_state(user_id,due_at);
CREATE INDEX ix_srs_review_user_date ON hanyu.srs_review(user_id,reviewed_at DESC);
CREATE INDEX ix_sync_user_date ON hanyu.sync_operation(user_id,received_at DESC);
CREATE INDEX ix_archive_actor ON hanyu.user_archive(archived_by);
CREATE INDEX ix_audit_actor ON hanyu.audit_log(actor_id,occurred_at DESC);
CREATE INDEX ix_audit_date ON hanyu.audit_log(occurred_at DESC);
CREATE INDEX ix_daily_report_user ON hanyu.daily_activity_report(user_id,activity_date DESC);
