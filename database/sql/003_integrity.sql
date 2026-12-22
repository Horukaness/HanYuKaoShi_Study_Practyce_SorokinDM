CREATE FUNCTION hanyu.current_actor() RETURNS uuid
LANGUAGE sql STABLE SET search_path=hanyu,pg_temp
AS $$ SELECT nullif(current_setting('hanyu.user_id',true),'')::uuid $$;
CREATE FUNCTION hanyu.assert_actor(p_user uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  IF p_user IS NULL OR p_user IS DISTINCT FROM hanyu.current_actor() OR
    NOT EXISTS (SELECT 1 FROM hanyu.app_user WHERE id=p_user AND status='active') THEN
    RAISE EXCEPTION 'Доступ к данным пользователя запрещён' USING ERRCODE='42501';
  END IF;
END $$;
CREATE FUNCTION hanyu.assert_editor() RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.assert_actor(hanyu.current_actor());
  IF NOT EXISTS (SELECT 1 FROM hanyu.app_user WHERE id=hanyu.current_actor() AND role_code='content_admin') THEN
    RAISE EXCEPTION 'Недостаточно прав для управления материалами' USING ERRCODE='42501';
  END IF;
END $$;
CREATE FUNCTION hanyu.content_record_version(p_table text,p_row jsonb) RETURNS uuid
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE v uuid;
BEGIN
  IF p_row ? 'content_version_id' THEN RETURN (p_row->>'content_version_id')::uuid; END IF;
  IF p_table IN ('word_category_link','word_example','word_character') THEN
    SELECT content_version_id INTO v FROM hanyu.word WHERE id=(p_row->>'word_id')::uuid;
  ELSIF p_table IN ('lesson_word','lesson_task') THEN
    SELECT content_version_id INTO v FROM hanyu.lesson WHERE id=(p_row->>'lesson_id')::uuid;
  ELSIF p_table IN ('task_option','task_token','task_accepted_answer') THEN
    SELECT content_version_id INTO v FROM hanyu.task WHERE id=(p_row->>'task_id')::uuid;
  ELSIF p_table='test_section' THEN
    SELECT content_version_id INTO v FROM hanyu.test_definition WHERE id=(p_row->>'test_id')::uuid;
  ELSIF p_table='test_task' THEN
    SELECT t.content_version_id INTO v FROM hanyu.test_definition t
      JOIN hanyu.test_section s ON s.test_id=t.id WHERE s.id=(p_row->>'section_id')::uuid;
  END IF;
  RETURN v;
END $$;
CREATE FUNCTION hanyu.guard_content_write() RETURNS trigger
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
DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY['media_asset','word','word_category_link','word_example','character',
    'word_character','lesson','lesson_word','task','task_option','task_token','task_accepted_answer',
    'lesson_task','test_definition','test_section','test_task']
  LOOP
    EXECUTE format('CREATE TRIGGER guard_content BEFORE INSERT OR UPDATE OR DELETE ON hanyu.%I FOR EACH ROW EXECUTE FUNCTION hanyu.guard_content_write()',table_name);
  END LOOP;
END $$;
CREATE FUNCTION hanyu.guard_version() RETURNS trigger
LANGUAGE plpgsql SET search_path=hanyu,pg_temp AS $$
BEGIN
  IF TG_OP='INSERT' THEN
    IF NEW.status<>'draft' THEN RAISE EXCEPTION 'Новая версия должна быть черновиком' USING ERRCODE='23514'; END IF;
    RETURN NEW;
  END IF;
  IF TG_OP='DELETE' THEN
    IF OLD.status<>'draft' THEN RAISE EXCEPTION 'Историю опубликованной версии удалять нельзя' USING ERRCODE='23514'; END IF;
    RETURN OLD;
  END IF;
  IF OLD.status='archived' OR (OLD.status='published' AND
    (NEW.status<>'archived' OR (to_jsonb(NEW)-'status')<>(to_jsonb(OLD)-'status'))) THEN
    RAISE EXCEPTION 'Опубликованная версия неизменяема' USING ERRCODE='23514';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER guard_version BEFORE INSERT OR UPDATE OR DELETE ON hanyu.content_version
FOR EACH ROW EXECUTE FUNCTION hanyu.guard_version();
CREATE FUNCTION hanyu.guard_study_identity() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NEW IS DISTINCT FROM OLD THEN RAISE EXCEPTION 'Идентификатор учебного элемента неизменяем' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER guard_study_identity BEFORE UPDATE ON hanyu.study_item
FOR EACH ROW EXECUTE FUNCTION hanyu.guard_study_identity();
CREATE FUNCTION hanyu.prepare_user() RETURNS trigger
LANGUAGE plpgsql SET search_path=hanyu,pg_temp AS $$
BEGIN
  INSERT INTO hanyu.user_settings(user_id) VALUES(NEW.id);
  RETURN NEW;
END $$;
CREATE TRIGGER prepare_user AFTER INSERT ON hanyu.app_user FOR EACH ROW EXECUTE FUNCTION hanyu.prepare_user();
CREATE FUNCTION hanyu.validate_timezone() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_timezone_names WHERE name=NEW.time_zone) THEN
    RAISE EXCEPTION 'Неизвестный часовой пояс' USING ERRCODE='23514';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER validate_timezone BEFORE INSERT OR UPDATE ON hanyu.user_settings
FOR EACH ROW EXECUTE FUNCTION hanyu.validate_timezone();
CREATE FUNCTION hanyu.audit_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE r jsonb;
BEGIN
  r:=CASE WHEN TG_OP='DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;
  INSERT INTO hanyu.audit_log(entity_name,row_key,operation,actor_id,database_role)
    VALUES(TG_TABLE_NAME,coalesce(r->>'id',r->>'user_id','')||coalesce('/'||(r->>'item_id'),''),
      TG_OP,hanyu.current_actor(),coalesce(nullif(current_setting('role',true),'none'),session_user));
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY['app_user','content_version','learning_attempt','srs_state']
  LOOP
    EXECUTE format('CREATE TRIGGER audit_change AFTER INSERT OR UPDATE OR DELETE ON hanyu.%I FOR EACH ROW EXECUTE FUNCTION hanyu.audit_change()',table_name);
  END LOOP;
END $$;
CREATE FUNCTION hanyu.guard_finished_attempt() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.status<>'in_progress' OR
    (TG_OP='UPDATE' AND ((to_jsonb(NEW)-ARRAY['status','completed_at'])<>(to_jsonb(OLD)-ARRAY['status','completed_at']))) THEN
    RAISE EXCEPTION 'Завершённую попытку изменять нельзя' USING ERRCODE='23514';
  END IF;
  IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Попытки сохраняются в истории' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER guard_finished_attempt BEFORE UPDATE OR DELETE ON hanyu.learning_attempt
FOR EACH ROW EXECUTE FUNCTION hanyu.guard_finished_attempt();
CREATE FUNCTION hanyu.immutable_history() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'История учебных действий неизменяема' USING ERRCODE='23514'; END $$;
DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY['attempt_answer','attempt_result','attempt_section_result','srs_review']
  LOOP
    EXECUTE format('CREATE TRIGGER immutable_history BEFORE UPDATE OR DELETE ON hanyu.%I FOR EACH ROW EXECUTE FUNCTION hanyu.immutable_history()',table_name);
  END LOOP;
END $$;
