ALTER TABLE hanyu.lesson_task ADD CONSTRAINT uq_lesson_task_owner UNIQUE(task_id);
ALTER TABLE hanyu.content_version ADD COLUMN package_schema smallint NOT NULL DEFAULT 1 CHECK(package_schema IN (1,2));
ALTER TABLE hanyu.content_version ALTER COLUMN package_schema SET DEFAULT 2;
UPDATE hanyu.content_version SET package_schema=2 WHERE status='draft';
ALTER TABLE hanyu.user_settings ADD COLUMN revision integer NOT NULL DEFAULT 0 CHECK(revision>=0);
ALTER TABLE hanyu.sync_operation DROP CONSTRAINT sync_operation_operation_type_check;
ALTER TABLE hanyu.sync_operation ADD CONSTRAINT sync_operation_operation_type_check
  CHECK(operation_type IN ('complete_attempt','srs_review','exercise_result','update_settings'));
CREATE TABLE hanyu.word_media (
  word_id uuid NOT NULL REFERENCES hanyu.word(id) ON DELETE CASCADE,
  media_asset_id uuid NOT NULL REFERENCES hanyu.media_asset(id) ON DELETE RESTRICT,
  position integer NOT NULL CHECK(position>=0),
  PRIMARY KEY(word_id,media_asset_id),
  UNIQUE(word_id,position)
);
CREATE TABLE hanyu.task_media (
  task_id uuid NOT NULL REFERENCES hanyu.task(id) ON DELETE CASCADE,
  media_asset_id uuid NOT NULL REFERENCES hanyu.media_asset(id) ON DELETE RESTRICT,
  position integer NOT NULL CHECK(position>=0),
  PRIMARY KEY(task_id,media_asset_id),
  UNIQUE(task_id,position)
);
INSERT INTO hanyu.word_media SELECT id,audio_asset_id,0 FROM hanyu.word WHERE audio_asset_id IS NOT NULL;
INSERT INTO hanyu.task_media SELECT id,media_asset_id,0 FROM hanyu.task WHERE media_asset_id IS NOT NULL;
CREATE INDEX ix_word_media_asset ON hanyu.word_media(media_asset_id);
CREATE INDEX ix_task_media_asset ON hanyu.task_media(media_asset_id);
CREATE TABLE hanyu.exercise_result (
  id uuid PRIMARY KEY REFERENCES hanyu.sync_operation(id) ON DELETE RESTRICT,
  user_id uuid NOT NULL REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  content_version_id uuid NOT NULL REFERENCES hanyu.content_version(id) ON DELETE RESTRICT,
  lesson_id uuid NOT NULL,
  task_id uuid NOT NULL,
  selected_option_id uuid,
  text_answer text,
  is_skipped boolean NOT NULL,
  is_correct boolean NOT NULL,
  started_at timestamptz NOT NULL,
  completed_at timestamptz NOT NULL CHECK(completed_at>=started_at),
  FOREIGN KEY(lesson_id,task_id) REFERENCES hanyu.lesson_task(lesson_id,task_id) ON DELETE RESTRICT,
  FOREIGN KEY(task_id,selected_option_id) REFERENCES hanyu.task_option(task_id,id) ON DELETE RESTRICT,
  CHECK((is_skipped AND selected_option_id IS NULL AND text_answer IS NULL AND NOT is_correct) OR
    (NOT is_skipped AND num_nonnulls(selected_option_id,text_answer)=1))
);
CREATE INDEX ix_exercise_user_date ON hanyu.exercise_result(user_id,completed_at DESC);
CREATE INDEX ix_exercise_version ON hanyu.exercise_result(content_version_id);
CREATE INDEX ix_exercise_lesson_task ON hanyu.exercise_result(lesson_id,task_id);
CREATE INDEX ix_exercise_task_option ON hanyu.exercise_result(task_id,selected_option_id);
CREATE TABLE hanyu.settings_change (
  id uuid PRIMARY KEY REFERENCES hanyu.sync_operation(id) ON DELETE RESTRICT,
  user_id uuid NOT NULL REFERENCES hanyu.app_user(id) ON DELETE RESTRICT,
  revision_after integer NOT NULL CHECK(revision_after>0),
  target_level smallint REFERENCES hanyu.hsk_level(id) ON DELETE RESTRICT,
  reminders_enabled boolean NOT NULL,
  reminder_hour smallint NOT NULL CHECK(reminder_hour BETWEEN 0 AND 23),
  reminder_minute smallint NOT NULL CHECK(reminder_minute BETWEEN 0 AND 59),
  time_zone text NOT NULL,
  changed_at timestamptz NOT NULL,
  UNIQUE(user_id,revision_after)
);
CREATE INDEX ix_settings_change_level ON hanyu.settings_change(target_level);
ALTER TABLE hanyu.daily_activity_report ADD COLUMN completed_exercises integer NOT NULL DEFAULT 0 CHECK(completed_exercises>=0);
CREATE FUNCTION hanyu.save_user_settings(p_event uuid,p_user uuid,p_device uuid,p_revision integer,
  p_level smallint,p_enabled boolean,p_hour smallint,p_minute smallint,p_zone text,p_changed_at timestamptz)
RETURNS hanyu.settings_change LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE settings hanyu.user_settings; outcome hanyu.settings_change;
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  IF p_revision IS NULL OR p_revision<0 OR p_enabled IS NULL OR p_hour IS NULL OR p_minute IS NULL OR
    p_zone IS NULL OR p_changed_at IS NULL THEN RAISE EXCEPTION 'Не заполнены настройки' USING ERRCODE='22023'; END IF;
  IF NOT hanyu.begin_sync_operation(p_event,p_user,p_device,'update_settings',jsonb_build_object(
    'revision',p_revision,'targetLevel',p_level,'enabled',p_enabled,'hour',p_hour,'minute',p_minute,'timeZone',p_zone),p_changed_at) THEN
    SELECT * INTO STRICT outcome FROM hanyu.settings_change WHERE id=p_event;
    RETURN outcome;
  END IF;
  SELECT * INTO STRICT settings FROM hanyu.user_settings WHERE user_id=p_user FOR UPDATE;
  IF settings.revision<>p_revision THEN RAISE EXCEPTION 'Настройки изменились на другом устройстве' USING ERRCODE='40001'; END IF;
  UPDATE hanyu.user_settings SET target_level=p_level,reminders_enabled=p_enabled,reminder_hour=p_hour,
    reminder_minute=p_minute,time_zone=p_zone,revision=revision+1 WHERE user_id=p_user;
  INSERT INTO hanyu.settings_change VALUES(p_event,p_user,p_revision+1,p_level,p_enabled,p_hour,p_minute,p_zone,p_changed_at)
    RETURNING * INTO outcome;
  UPDATE hanyu.sync_operation SET status='confirmed' WHERE id=p_event;
  RETURN outcome;
END $$;
CREATE FUNCTION hanyu.save_exercise_result(p_event uuid,p_user uuid,p_device uuid,p_lesson uuid,p_task uuid,
  p_option uuid,p_text text,p_skipped boolean,p_started_at timestamptz,p_completed_at timestamptz)
RETURNS hanyu.exercise_result LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE version_id uuid; answer_kind text; outcome hanyu.exercise_result;
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  IF p_skipped IS NULL OR p_started_at IS NULL OR p_completed_at IS NULL OR p_completed_at<p_started_at THEN
    RAISE EXCEPTION 'Неверные параметры результата упражнения' USING ERRCODE='22023';
  END IF;
  IF NOT hanyu.begin_sync_operation(p_event,p_user,p_device,'exercise_result',jsonb_build_object(
    'lessonId',p_lesson,'taskId',p_task,'optionId',p_option,'text',p_text,'skipped',p_skipped,'startedAt',p_started_at),p_completed_at) THEN
    SELECT * INTO STRICT outcome FROM hanyu.exercise_result WHERE id=p_event;
    RETURN outcome;
  END IF;
  SELECT l.content_version_id,tt.answer_kind INTO version_id,answer_kind FROM hanyu.lesson l
    JOIN hanyu.lesson_task lt ON lt.lesson_id=l.id JOIN hanyu.task t ON t.id=lt.task_id
    JOIN hanyu.task_type tt ON tt.code=t.type_code JOIN hanyu.content_version v ON v.id=l.content_version_id
    WHERE l.id=p_lesson AND t.id=p_task AND l.is_enabled AND v.status IN ('published','archived');
  IF version_id IS NULL THEN RAISE EXCEPTION 'Задание недоступно в выбранном уроке' USING ERRCODE='23514'; END IF;
  IF (p_skipped AND num_nonnulls(p_option,p_text)>0) OR (NOT p_skipped AND
    ((answer_kind='choice' AND (p_option IS NULL OR p_text IS NOT NULL)) OR
     (answer_kind<>'choice' AND (p_text IS NULL OR p_option IS NOT NULL)))) THEN
    RAISE EXCEPTION 'Формат ответа не соответствует заданию' USING ERRCODE='23514';
  END IF;
  INSERT INTO hanyu.exercise_result VALUES(p_event,p_user,version_id,p_lesson,p_task,p_option,p_text,p_skipped,
    hanyu.grade_task(p_task,p_option,p_text,p_skipped),p_started_at,p_completed_at) RETURNING * INTO outcome;
  UPDATE hanyu.sync_operation SET status='confirmed' WHERE id=p_event;
  RETURN outcome;
END $$;
CREATE FUNCTION hanyu.export_user_progress(p_user uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  RETURN jsonb_build_object('schemaVersion',1,'userId',p_user,
    'settings',(SELECT to_jsonb(s) FROM hanyu.user_settings s WHERE user_id=p_user),
    'attempts',(SELECT coalesce(jsonb_agg(to_jsonb(a) ORDER BY a.id),'[]') FROM hanyu.learning_attempt a WHERE user_id=p_user),
    'answers',(SELECT coalesce(jsonb_agg(to_jsonb(aa) ORDER BY aa.id),'[]') FROM hanyu.attempt_answer aa
      JOIN hanyu.learning_attempt a ON a.id=aa.attempt_id WHERE a.user_id=p_user),
    'results',(SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY r.attempt_id),'[]') FROM hanyu.attempt_result r
      JOIN hanyu.learning_attempt a ON a.id=r.attempt_id WHERE a.user_id=p_user),
    'sectionResults',(SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY r.attempt_id,r.section_id),'[]') FROM hanyu.attempt_section_result r
      JOIN hanyu.learning_attempt a ON a.id=r.attempt_id WHERE a.user_id=p_user),
    'exercises',(SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY r.id),'[]') FROM hanyu.exercise_result r WHERE user_id=p_user),
    'srsStates',(SELECT coalesce(jsonb_agg(to_jsonb(s) ORDER BY s.item_id),'[]') FROM hanyu.srs_state s WHERE user_id=p_user),
    'srsReviews',(SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY r.id),'[]') FROM hanyu.srs_review r WHERE user_id=p_user),
    'settingsChanges',(SELECT coalesce(jsonb_agg(to_jsonb(c) ORDER BY c.revision_after),'[]') FROM hanyu.settings_change c WHERE user_id=p_user),
    'confirmedEvents',(SELECT coalesce(jsonb_agg(id ORDER BY id),'[]') FROM hanyu.sync_operation WHERE user_id=p_user AND status='confirmed'));
END $$;
CREATE OR REPLACE VIEW hanyu.v_lesson_progress AS
SELECT u.id AS user_id,l.id AS lesson_id,l.content_version_id,l.hsk_level_id,l.title,
  count(lt.task_id)::integer AS required_tasks,
  count(lt.task_id) FILTER(WHERE EXISTS(SELECT 1 FROM hanyu.learning_attempt a JOIN hanyu.attempt_answer aa ON aa.attempt_id=a.id
    WHERE a.user_id=u.id AND a.lesson_id=l.id AND a.status='completed' AND aa.task_id=lt.task_id AND aa.is_correct)
    OR EXISTS(SELECT 1 FROM hanyu.exercise_result r WHERE r.user_id=u.id AND r.lesson_id=l.id AND r.task_id=lt.task_id AND r.is_correct))::integer AS completed_tasks
FROM hanyu.app_user u CROSS JOIN hanyu.lesson l LEFT JOIN hanyu.lesson_task lt ON lt.lesson_id=l.id
WHERE l.is_enabled AND hanyu.can_read_version(l.content_version_id) GROUP BY u.id,l.id;
CREATE VIEW hanyu.v_my_exercise_history AS SELECT * FROM hanyu.exercise_result WHERE user_id=hanyu.current_actor();
CREATE OR REPLACE VIEW hanyu.v_my_statistics AS
SELECT u.id AS user_id,
  (SELECT count(*) FROM hanyu.learning_attempt a WHERE a.user_id=u.id AND a.status='completed') AS completed_attempts,
  (SELECT count(*) FROM hanyu.v_lesson_progress p WHERE p.user_id=u.id AND p.required_tasks>0 AND p.completed_tasks=p.required_tasks) AS completed_lessons,
  (SELECT count(*) FROM hanyu.srs_state s JOIN hanyu.study_item i ON i.id=s.item_id WHERE s.user_id=u.id AND i.kind='word') AS learning_words,
  (SELECT count(*) FROM hanyu.srs_state s JOIN hanyu.study_item i ON i.id=s.item_id WHERE s.user_id=u.id AND i.kind='character') AS learning_characters,
  (SELECT count(*) FROM hanyu.srs_state s WHERE s.user_id=u.id AND s.due_at<=now()) AS due_reviews,
  (SELECT count(*) FROM hanyu.srs_review sr WHERE sr.user_id=u.id) AS completed_reviews,
  (SELECT count(*) FROM hanyu.exercise_result r WHERE r.user_id=u.id) AS completed_exercises
FROM hanyu.app_user u WHERE u.id=hanyu.current_actor();
CREATE OR REPLACE VIEW hanyu.v_task_difficulty AS
SELECT t.id AS task_id,t.hsk_level_id,t.skill,t.prompt,count(*) AS answers,
  count(*) FILTER(WHERE NOT r.is_correct) AS errors,
  round(100.0*count(*) FILTER(WHERE NOT r.is_correct)/count(*),2) AS error_percent
FROM hanyu.task t JOIN (
  SELECT aa.task_id,aa.is_correct FROM hanyu.attempt_answer aa JOIN hanyu.learning_attempt a ON a.id=aa.attempt_id WHERE a.status='completed'
  UNION ALL SELECT task_id,is_correct FROM hanyu.exercise_result
) r ON r.task_id=t.id GROUP BY t.id;
CREATE OR REPLACE FUNCTION hanyu.refresh_daily_activity(p_date date) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE affected integer; starts_at timestamptz; ends_at timestamptz;
BEGIN
  IF p_date IS NULL THEN RAISE EXCEPTION 'Дата не указана' USING ERRCODE='22023'; END IF;
  PERFORM pg_advisory_xact_lock(193712,p_date-DATE '2000-01-01');
  starts_at:=p_date::timestamp AT TIME ZONE 'Europe/Moscow'; ends_at:=(p_date+1)::timestamp AT TIME ZONE 'Europe/Moscow';
  WITH activity AS (
    SELECT a.user_id,1 AS attempts,0 AS exercises,r.correct_count AS correct_answers,r.question_count AS total_answers,0 AS reviews
      FROM hanyu.learning_attempt a JOIN hanyu.attempt_result r ON r.attempt_id=a.id
      WHERE a.status='completed' AND a.completed_at>=starts_at AND a.completed_at<ends_at
    UNION ALL SELECT user_id,0,1,is_correct::integer,1,0 FROM hanyu.exercise_result WHERE completed_at>=starts_at AND completed_at<ends_at
    UNION ALL SELECT user_id,0,0,0,0,1 FROM hanyu.srs_review WHERE reviewed_at>=starts_at AND reviewed_at<ends_at
  )
  INSERT INTO hanyu.daily_activity_report(activity_date,user_id,completed_attempts,completed_exercises,correct_answers,total_answers,srs_reviews)
  SELECT p_date,user_id,sum(attempts),sum(exercises),sum(correct_answers),sum(total_answers),sum(reviews) FROM activity GROUP BY user_id
  ON CONFLICT(activity_date,user_id) DO UPDATE SET completed_attempts=excluded.completed_attempts,
    completed_exercises=excluded.completed_exercises,correct_answers=excluded.correct_answers,total_answers=excluded.total_answers,
    srs_reviews=excluded.srs_reviews,refreshed_at=now();
  GET DIAGNOSTICS affected=ROW_COUNT; RETURN affected;
END $$;

CREATE OR REPLACE FUNCTION hanyu.content_record_version(p_table text,p_row jsonb) RETURNS uuid
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE v uuid;
BEGIN
  IF p_row ? 'content_version_id' THEN RETURN (p_row->>'content_version_id')::uuid; END IF;
  IF p_table IN ('word_category_link','word_example','word_character','word_media') THEN
    SELECT content_version_id INTO v FROM hanyu.word WHERE id=(p_row->>'word_id')::uuid;
  ELSIF p_table IN ('lesson_word','lesson_task') THEN
    SELECT content_version_id INTO v FROM hanyu.lesson WHERE id=(p_row->>'lesson_id')::uuid;
  ELSIF p_table IN ('task_option','task_token','task_accepted_answer','task_media') THEN
    SELECT content_version_id INTO v FROM hanyu.task WHERE id=(p_row->>'task_id')::uuid;
  ELSIF p_table='test_section' THEN
    SELECT content_version_id INTO v FROM hanyu.test_definition WHERE id=(p_row->>'test_id')::uuid;
  ELSIF p_table='test_task' THEN
    SELECT t.content_version_id INTO v FROM hanyu.test_definition t
      JOIN hanyu.test_section s ON s.test_id=t.id WHERE s.id=(p_row->>'section_id')::uuid;
  END IF;
  RETURN v;
END $$;

CREATE OR REPLACE FUNCTION hanyu.validate_test(p_test uuid) RETURNS void
LANGUAGE plpgsql STABLE SET search_path=hanyu,pg_temp AS $$
DECLARE definition hanyu.test_definition; spec hanyu.hsk_level; actual integer; expected integer; section_code text;
BEGIN
  SELECT * INTO STRICT definition FROM hanyu.test_definition WHERE id=p_test;
  IF NOT EXISTS (SELECT 1 FROM hanyu.test_task tt JOIN hanyu.test_section s ON s.id=tt.section_id WHERE s.test_id=p_test) THEN
    RAISE EXCEPTION 'В тесте нет заданий' USING ERRCODE='23514';
  END IF;
  IF EXISTS (SELECT 1 FROM hanyu.test_task tt JOIN hanyu.test_section s ON s.id=tt.section_id
    JOIN hanyu.task t ON t.id=tt.task_id WHERE s.test_id=p_test AND
    (t.content_version_id<>definition.content_version_id OR t.skill<>s.code OR
    (definition.kind='mock' AND t.hsk_level_id<>definition.hsk_level_id))) THEN
    RAISE EXCEPTION 'Неверная версия или уровень задания' USING ERRCODE='23514';
  END IF;
  IF definition.kind='mock' THEN
    SELECT * INTO STRICT spec FROM hanyu.hsk_level WHERE id=definition.hsk_level_id;
    IF definition.duration_seconds<>spec.working_seconds THEN RAISE EXCEPTION 'Неверная продолжительность экзамена' USING ERRCODE='23514'; END IF;
    FOREACH section_code IN ARRAY ARRAY['listening','reading','writing'] LOOP
      expected:=CASE section_code WHEN 'listening' THEN spec.listening_count WHEN 'reading' THEN spec.reading_count ELSE spec.writing_count END;
      SELECT count(*) INTO actual FROM hanyu.test_section s JOIN hanyu.test_task tt ON tt.section_id=s.id
        WHERE s.test_id=p_test AND s.code=section_code;
      IF actual<>expected THEN RAISE EXCEPTION 'Раздел %: требуется % заданий, найдено %',section_code,expected,actual USING ERRCODE='23514'; END IF;
    END LOOP;
    IF EXISTS (SELECT 1 FROM hanyu.test_section WHERE test_id=p_test AND
      (code NOT IN ('listening','reading','writing') OR max_score<>100 OR (code='writing' AND spec.writing_count=0))) THEN
      RAISE EXCEPTION 'Неверный состав разделов экзамена' USING ERRCODE='23514';
    END IF;
  ELSE
    IF EXISTS (SELECT 1 FROM generate_series(1,3) level CROSS JOIN
      (VALUES('vocabulary'),('grammar'),('listening')) skill(code)
      WHERE (SELECT count(*) FROM hanyu.test_task tt JOIN hanyu.test_section s ON s.id=tt.section_id
        JOIN hanyu.task t ON t.id=tt.task_id WHERE s.test_id=p_test AND t.hsk_level_id=level AND t.skill=skill.code)<>2) OR
      (SELECT count(*) FROM hanyu.test_task tt JOIN hanyu.test_section s ON s.id=tt.section_id WHERE s.test_id=p_test)<>18 THEN
      RAISE EXCEPTION 'Диагностика должна содержать по два вопроса на каждый навык каждого уровня' USING ERRCODE='23514';
    END IF;
  END IF;
  IF EXISTS (SELECT 1 FROM hanyu.test_task tt JOIN hanyu.test_section s ON s.id=tt.section_id
    JOIN hanyu.task t ON t.id=tt.task_id LEFT JOIN hanyu.media_asset m ON m.id=t.media_asset_id
    WHERE s.test_id=p_test AND (s.code='listening' OR t.skill='listening') AND (m.id IS NULL OR m.kind<>'audio') AND NOT EXISTS(SELECT 1 FROM hanyu.task_media tm JOIN hanyu.media_asset linked ON linked.id=tm.media_asset_id WHERE tm.task_id=t.id AND linked.kind='audio')) THEN
    RAISE EXCEPTION 'Отсутствует обязательная аудиозапись' USING ERRCODE='23514';
  END IF;
END $$;

CREATE OR REPLACE FUNCTION hanyu.publish_content_version(p_version uuid) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE v hanyu.content_version; t record; correct_options integer; option_count integer; hash_value text;
BEGIN
  PERFORM hanyu.assert_editor();
  SELECT * INTO STRICT v FROM hanyu.content_version WHERE id=p_version FOR UPDATE;
  IF v.status='published' THEN RETURN v.manifest_sha256; END IF;
  IF v.status<>'draft' THEN RAISE EXCEPTION 'Архивную версию нельзя опубликовать повторно' USING ERRCODE='23514'; END IF;
  IF NOT EXISTS (SELECT 1 FROM hanyu.word WHERE content_version_id=p_version) OR
    NOT EXISTS (SELECT 1 FROM hanyu.lesson WHERE content_version_id=p_version AND is_enabled) THEN
    RAISE EXCEPTION 'Не заполнен учебный каталог' USING ERRCODE='23514';
  END IF;
  IF EXISTS (SELECT 1 FROM hanyu.lesson l WHERE l.content_version_id=p_version AND l.is_enabled
    AND NOT EXISTS (SELECT 1 FROM hanyu.lesson_task lt WHERE lt.lesson_id=l.id)) THEN
    RAISE EXCEPTION 'В уроке нет заданий' USING ERRCODE='23514';
  END IF;
  FOR t IN SELECT task.id,tt.answer_kind,task.skill,task.media_asset_id FROM hanyu.task task
    JOIN hanyu.task_type tt ON tt.code=task.type_code WHERE content_version_id=p_version
  LOOP
    SELECT count(*),count(*) FILTER(WHERE is_correct) INTO option_count,correct_options FROM hanyu.task_option WHERE task_id=t.id;
    IF t.answer_kind='choice' AND (option_count<2 OR correct_options<>1) THEN
      RAISE EXCEPTION 'У задания выбора должны быть варианты и один правильный ответ' USING ERRCODE='23514';
    ELSIF t.answer_kind='sentence' AND (SELECT count(*) FROM hanyu.task_token WHERE task_id=t.id)<2 THEN
      RAISE EXCEPTION 'Недостаточно слов для составления предложения' USING ERRCODE='23514';
    ELSIF t.answer_kind='text' AND NOT EXISTS (SELECT 1 FROM hanyu.task_accepted_answer WHERE task_id=t.id) THEN
      RAISE EXCEPTION 'Не задан допустимый текстовый ответ' USING ERRCODE='23514';
    END IF;
    IF t.skill='listening' AND NOT EXISTS (SELECT 1 FROM hanyu.media_asset WHERE id=t.media_asset_id AND kind='audio') AND NOT EXISTS(SELECT 1 FROM hanyu.task_media tm JOIN hanyu.media_asset m ON m.id=tm.media_asset_id WHERE tm.task_id=t.id AND m.kind='audio') THEN
      RAISE EXCEPTION 'У задания аудирования нет аудиофайла' USING ERRCODE='23514';
    END IF;
  END LOOP;
  FOR t IN SELECT id FROM hanyu.test_definition WHERE content_version_id=p_version AND is_active LOOP
    PERFORM hanyu.validate_test(t.id);
  END LOOP;
  hash_value:=encode(sha256(convert_to(hanyu.content_payload(p_version)::text,'UTF8')),'hex');
  UPDATE hanyu.content_version SET status='published',published_at=clock_timestamp(),manifest_sha256=hash_value WHERE id=p_version;
  RETURN hash_value;
END $$;

CREATE OR REPLACE FUNCTION hanyu.can_read_version(p_version uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
  SELECT EXISTS (SELECT 1 FROM hanyu.content_version WHERE id=p_version AND status='published')
    OR EXISTS (SELECT 1 FROM hanyu.learning_attempt WHERE content_version_id=p_version AND user_id=hanyu.current_actor())
    OR EXISTS(SELECT 1 FROM hanyu.exercise_result WHERE content_version_id=p_version AND user_id=hanyu.current_actor())
$$;


ALTER FUNCTION hanyu.content_payload(uuid) RENAME TO content_payload_v1;
CREATE FUNCTION hanyu.content_payload(p_version uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=hanyu,pg_temp AS $$
  SELECT CASE WHEN v.package_schema=1 THEN hanyu.content_payload_v1(p_version)
    ELSE hanyu.content_payload_v1(p_version)||jsonb_build_object('schemaVersion',2,
      'wordMedia',(SELECT coalesce(jsonb_agg(to_jsonb(wm) ORDER BY wm.word_id,wm.position),'[]')
        FROM hanyu.word_media wm JOIN hanyu.word w ON w.id=wm.word_id WHERE w.content_version_id=p_version),
      'taskMedia',(SELECT coalesce(jsonb_agg(to_jsonb(tm) ORDER BY tm.task_id,tm.position),'[]')
        FROM hanyu.task_media tm JOIN hanyu.task t ON t.id=tm.task_id WHERE t.content_version_id=p_version)) END
    FROM hanyu.content_version v WHERE v.id=p_version
$$;
CREATE FUNCTION hanyu.attach_primary_media() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  IF TG_TABLE_NAME='word' THEN
    IF NEW.audio_asset_id IS NULL THEN RETURN NEW; END IF;
    INSERT INTO hanyu.word_media(word_id,media_asset_id,position)
      SELECT NEW.id,NEW.audio_asset_id,coalesce(max(position)+1,0) FROM hanyu.word_media WHERE word_id=NEW.id
      ON CONFLICT(word_id,media_asset_id) DO NOTHING;
  ELSIF TG_TABLE_NAME='task' THEN
    IF NEW.media_asset_id IS NULL THEN RETURN NEW; END IF;
    INSERT INTO hanyu.task_media(task_id,media_asset_id,position)
      SELECT NEW.id,NEW.media_asset_id,coalesce(max(position)+1,0) FROM hanyu.task_media WHERE task_id=NEW.id
      ON CONFLICT(task_id,media_asset_id) DO NOTHING;
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER attach_primary_media AFTER INSERT OR UPDATE OF audio_asset_id ON hanyu.word
  FOR EACH ROW EXECUTE FUNCTION hanyu.attach_primary_media();
CREATE TRIGGER attach_primary_media AFTER INSERT OR UPDATE OF media_asset_id ON hanyu.task
  FOR EACH ROW EXECUTE FUNCTION hanyu.attach_primary_media();
CREATE TRIGGER guard_content BEFORE INSERT OR UPDATE OR DELETE ON hanyu.word_media
  FOR EACH ROW EXECUTE FUNCTION hanyu.guard_content_write();
CREATE TRIGGER guard_content BEFORE INSERT OR UPDATE OR DELETE ON hanyu.task_media
  FOR EACH ROW EXECUTE FUNCTION hanyu.guard_content_write();
CREATE TRIGGER immutable_history BEFORE UPDATE OR DELETE ON hanyu.exercise_result
  FOR EACH ROW EXECUTE FUNCTION hanyu.immutable_history();
CREATE TRIGGER immutable_history BEFORE UPDATE OR DELETE ON hanyu.settings_change
  FOR EACH ROW EXECUTE FUNCTION hanyu.immutable_history();
DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY['word_media','task_media','exercise_result','settings_change'] LOOP
    EXECUTE format('ALTER TABLE hanyu.%I OWNER TO hanyu_owner',table_name);
    EXECUTE format('ALTER TABLE hanyu.%I ENABLE ROW LEVEL SECURITY',table_name);
    EXECUTE format('REVOKE ALL ON hanyu.%I FROM PUBLIC',table_name);
    EXECUTE format('GRANT SELECT ON hanyu.%I TO hanyu_api',table_name);
    IF table_name IN ('word_media','task_media') THEN
      EXECUTE format('CREATE POLICY content_read ON hanyu.%I FOR SELECT TO hanyu_api USING(hanyu.can_read_version(hanyu.content_record_version(%L,to_jsonb(%I.*))))',table_name,table_name,table_name);
      EXECUTE format('CREATE POLICY content_edit ON hanyu.%I TO hanyu_content_admin USING(hanyu.is_editor()) WITH CHECK(hanyu.is_editor())',table_name);
      EXECUTE format('GRANT SELECT,INSERT,UPDATE,DELETE ON hanyu.%I TO hanyu_content_admin',table_name);
    ELSE
      EXECUTE format('CREATE POLICY progress_own ON hanyu.%I FOR SELECT TO hanyu_api USING(user_id=hanyu.current_actor())',table_name);
    END IF;
  END LOOP;
END $$;
ALTER VIEW hanyu.v_my_exercise_history OWNER TO hanyu_owner;
GRANT SELECT ON hanyu.v_my_exercise_history TO hanyu_api;
REVOKE UPDATE ON hanyu.user_settings FROM hanyu_api;
REVOKE UPDATE(target_level,reminders_enabled,reminder_hour,reminder_minute,time_zone) ON hanyu.user_settings FROM hanyu_api;
DO $$
DECLARE routine regprocedure;
BEGIN
  FOR routine IN SELECT p.oid::regprocedure FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
    WHERE n.nspname='hanyu' AND p.proname IN ('content_payload','content_payload_v1','attach_primary_media',
      'save_user_settings','save_exercise_result','export_user_progress') LOOP
    EXECUTE format('ALTER FUNCTION %s OWNER TO hanyu_owner',routine);
    EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC',routine);
  END LOOP;
END $$;
GRANT EXECUTE ON FUNCTION hanyu.save_user_settings(uuid,uuid,uuid,integer,smallint,boolean,smallint,smallint,text,timestamptz),
  hanyu.save_exercise_result(uuid,uuid,uuid,uuid,uuid,uuid,text,boolean,timestamptz,timestamptz),
  hanyu.export_user_progress(uuid) TO hanyu_api;

CREATE OR REPLACE FUNCTION hanyu.guard_version() RETURNS trigger
LANGUAGE plpgsql SET search_path=hanyu,pg_temp AS $$
BEGIN
  IF TG_OP='INSERT' THEN
    IF NEW.package_schema<>2 THEN RAISE EXCEPTION 'Для новой версии требуется формат пакета 2' USING ERRCODE='23514'; END IF;
    IF NEW.status<>'draft' THEN RAISE EXCEPTION 'Новая версия должна быть черновиком' USING ERRCODE='23514'; END IF;
    RETURN NEW;
  END IF;
  IF TG_OP='DELETE' THEN
    IF OLD.status<>'draft' THEN RAISE EXCEPTION 'Историю опубликованной версии удалять нельзя' USING ERRCODE='23514'; END IF;
    RETURN OLD;
  END IF;
  IF NEW.package_schema IS DISTINCT FROM OLD.package_schema THEN RAISE EXCEPTION 'Формат существующего пакета неизменяем' USING ERRCODE='23514'; END IF;
  IF OLD.status='archived' OR (OLD.status='published' AND
    (NEW.status<>'archived' OR (to_jsonb(NEW)-'status')<>(to_jsonb(OLD)-'status'))) THEN
    RAISE EXCEPTION 'Опубликованная версия неизменяема' USING ERRCODE='23514';
  END IF;
  RETURN NEW;
END $$;


CREATE FUNCTION hanyu.guard_primary_media_link() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE required boolean;
BEGIN
  IF TG_TABLE_NAME='word_media' THEN
    SELECT EXISTS(SELECT 1 FROM hanyu.word WHERE id=OLD.word_id AND audio_asset_id=OLD.media_asset_id) INTO required;
    IF TG_OP='UPDATE' AND NEW.word_id=OLD.word_id AND NEW.media_asset_id=OLD.media_asset_id THEN RETURN NEW; END IF;
  ELSE
    SELECT EXISTS(SELECT 1 FROM hanyu.task WHERE id=OLD.task_id AND media_asset_id=OLD.media_asset_id) INTO required;
    IF TG_OP='UPDATE' AND NEW.task_id=OLD.task_id AND NEW.media_asset_id=OLD.media_asset_id THEN RETURN NEW; END IF;
  END IF;
  IF required THEN RAISE EXCEPTION 'Сначала измените основную ссылку на медиа' USING ERRCODE='23514'; END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
ALTER FUNCTION hanyu.guard_primary_media_link() OWNER TO hanyu_owner;
REVOKE ALL ON FUNCTION hanyu.guard_primary_media_link() FROM PUBLIC;
CREATE TRIGGER guard_primary_media_link BEFORE DELETE OR UPDATE ON hanyu.word_media
FOR EACH ROW EXECUTE FUNCTION hanyu.guard_primary_media_link();
CREATE TRIGGER guard_primary_media_link BEFORE DELETE OR UPDATE ON hanyu.task_media
FOR EACH ROW EXECUTE FUNCTION hanyu.guard_primary_media_link();

CREATE OR REPLACE FUNCTION hanyu.guard_content_write() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE v_old uuid; v_new uuid; r jsonb; other_version uuid; kind_value text;
BEGIN
  IF TG_OP<>'INSERT' THEN
    v_old:=hanyu.content_record_version(TG_TABLE_NAME,to_jsonb(OLD));
    IF v_old IS NOT NULL AND NOT EXISTS (SELECT 1 FROM hanyu.content_version WHERE id=v_old AND status='draft') THEN
      RAISE EXCEPTION 'Опубликованный материал изменять нельзя' USING ERRCODE='23514';
    END IF;
  END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; END IF;
  r:=to_jsonb(NEW);
  v_new:=hanyu.content_record_version(TG_TABLE_NAME,r);
  IF TG_OP='UPDATE' AND v_old IS DISTINCT FROM v_new THEN
    RAISE EXCEPTION 'Материал нельзя переносить между версиями; создайте новую запись' USING ERRCODE='23514';
  END IF;
  IF v_new IS NULL OR NOT EXISTS (SELECT 1 FROM hanyu.content_version WHERE id=v_new AND status='draft') THEN
    RAISE EXCEPTION 'Материал должен относиться к черновику версии' USING ERRCODE='23514';
  END IF;
  IF TG_TABLE_NAME='word_character' THEN
    SELECT content_version_id INTO other_version FROM hanyu.character WHERE id=(r->>'character_id')::uuid;
  ELSIF TG_TABLE_NAME='lesson_word' THEN
    SELECT content_version_id INTO other_version FROM hanyu.word WHERE id=(r->>'word_id')::uuid;
  ELSIF TG_TABLE_NAME IN ('lesson_task','test_task') THEN
    SELECT content_version_id INTO other_version FROM hanyu.task WHERE id=(r->>'task_id')::uuid;
  END IF;
  IF other_version IS NOT NULL AND other_version<>v_new THEN
    RAISE EXCEPTION 'Связанные материалы принадлежат разным версиям' USING ERRCODE='23514';
  END IF;
  IF TG_TABLE_NAME IN ('word','character') THEN
    SELECT kind INTO kind_value FROM hanyu.study_item WHERE id=(r->>'item_id')::uuid;
    IF kind_value IS DISTINCT FROM TG_TABLE_NAME THEN
      RAISE EXCEPTION 'Неверный тип элемента для повторения' USING ERRCODE='23514';
    END IF;
  END IF;
  FOR other_version,kind_value IN
    SELECT m.content_version_id,m.kind FROM hanyu.media_asset m
    WHERE m.id IN (nullif(r->>'audio_asset_id','')::uuid,nullif(r->>'strokes_asset_id','')::uuid,nullif(r->>'media_asset_id','')::uuid)
  LOOP
    IF other_version<>v_new THEN RAISE EXCEPTION 'Медиа относится к другой версии' USING ERRCODE='23514'; END IF;
  END LOOP;
  IF r->>'audio_asset_id' IS NOT NULL AND NOT EXISTS
    (SELECT 1 FROM hanyu.media_asset WHERE id=(r->>'audio_asset_id')::uuid AND kind='audio') THEN
    RAISE EXCEPTION 'Для произношения нужна аудиозапись' USING ERRCODE='23514';
  END IF;
  IF r->>'strokes_asset_id' IS NOT NULL AND NOT EXISTS
    (SELECT 1 FROM hanyu.media_asset WHERE id=(r->>'strokes_asset_id')::uuid AND kind='strokes') THEN
    RAISE EXCEPTION 'Нужны данные порядка черт' USING ERRCODE='23514';
  END IF;
  IF TG_TABLE_NAME='test_task' AND EXISTS (
    SELECT 1 FROM hanyu.test_task tt
    JOIN hanyu.test_section old_section ON old_section.id=tt.section_id
    JOIN hanyu.test_section new_section ON new_section.test_id=old_section.test_id
    WHERE new_section.id=(r->>'section_id')::uuid AND tt.task_id=(r->>'task_id')::uuid
      AND (TG_OP='INSERT' OR tt.section_id<>(to_jsonb(OLD)->>'section_id')::uuid)
  ) THEN
    RAISE EXCEPTION 'Задание уже включено в экзамен' USING ERRCODE='23505';
  END IF;
  RETURN NEW;
END $$;