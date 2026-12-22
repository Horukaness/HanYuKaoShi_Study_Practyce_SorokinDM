CREATE FUNCTION hanyu.is_editor() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
  SELECT EXISTS(SELECT 1 FROM hanyu.app_user WHERE id=hanyu.current_actor() AND status='active' AND role_code='content_admin')
$$;
CREATE FUNCTION hanyu.register_user(p_id uuid,p_email text,p_hash text,p_name text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE existing hanyu.app_user;
BEGIN
  SELECT * INTO existing FROM hanyu.app_user WHERE id=p_id;
  IF FOUND THEN
    IF existing.email<>lower(btrim(p_email)) OR existing.password_hash<>p_hash OR existing.display_name<>p_name THEN
      RAISE EXCEPTION 'UUID учётной записи уже использован' USING ERRCODE='23505';
    END IF;
    RETURN p_id;
  END IF;
  INSERT INTO hanyu.app_user(id,email,password_hash,display_name,role_code)
    VALUES(p_id,lower(btrim(p_email)),p_hash,btrim(p_name),'learner');
  RETURN p_id;
END $$;
CREATE FUNCTION hanyu.authentication_record(p_email text)
RETURNS TABLE(id uuid,password_hash text,role_code text,status text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
  SELECT id,password_hash,role_code,status FROM hanyu.app_user WHERE email=lower(btrim(p_email))
$$;
CREATE FUNCTION hanyu.guard_reference_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE used boolean;
BEGIN
  IF TG_TABLE_NAME='hsk_level' THEN
    SELECT EXISTS(SELECT 1 FROM hanyu.content_version WHERE status<>'draft') INTO used;
  ELSIF TG_TABLE_NAME='task_type' THEN
    SELECT EXISTS(SELECT 1 FROM hanyu.task t JOIN hanyu.content_version v ON v.id=t.content_version_id
      WHERE t.type_code=OLD.code AND v.status<>'draft') INTO used;
  ELSE
    SELECT EXISTS(SELECT 1 FROM hanyu.word_category_link l JOIN hanyu.word w ON w.id=l.word_id
      JOIN hanyu.content_version v ON v.id=w.content_version_id WHERE l.category_code=OLD.code AND v.status<>'draft') INTO used;
  END IF;
  IF used THEN RAISE EXCEPTION 'Справочник используется опубликованной версией' USING ERRCODE='23514'; END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
CREATE TRIGGER guard_reference_change BEFORE UPDATE OR DELETE ON hanyu.hsk_level FOR EACH ROW EXECUTE FUNCTION hanyu.guard_reference_change();
CREATE TRIGGER guard_reference_change BEFORE UPDATE OR DELETE ON hanyu.task_type FOR EACH ROW EXECUTE FUNCTION hanyu.guard_reference_change();
CREATE TRIGGER guard_reference_change BEFORE UPDATE OR DELETE ON hanyu.word_category FOR EACH ROW EXECUTE FUNCTION hanyu.guard_reference_change();
CREATE FUNCTION hanyu.validate_attempt_target() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE expected_version uuid;
BEGIN
  IF NEW.lesson_id IS NOT NULL THEN
    SELECT content_version_id INTO expected_version FROM hanyu.lesson WHERE id=NEW.lesson_id;
  ELSE
    SELECT content_version_id INTO expected_version FROM hanyu.test_definition WHERE id=NEW.test_id;
  END IF;
  IF expected_version IS DISTINCT FROM NEW.content_version_id THEN RAISE EXCEPTION 'Попытка ссылается на другую версию материала' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER validate_attempt_target BEFORE INSERT ON hanyu.learning_attempt FOR EACH ROW EXECUTE FUNCTION hanyu.validate_attempt_target();
CREATE FUNCTION hanyu.validate_attempt_answer() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE a hanyu.learning_attempt; expected boolean;
BEGIN
  SELECT * INTO STRICT a FROM hanyu.learning_attempt WHERE id=NEW.attempt_id;
  IF a.status<>'in_progress' OR NOT EXISTS (SELECT 1 FROM hanyu.attempt_tasks(a.id) WHERE task_id=NEW.task_id) OR
    NEW.answered_at<a.started_at OR (a.deadline_at IS NOT NULL AND NEW.answered_at>a.deadline_at) THEN
    RAISE EXCEPTION 'Ответ не соответствует попытке' USING ERRCODE='23514';
  END IF;
  expected:=hanyu.grade_task(NEW.task_id,NEW.selected_option_id,NEW.text_answer,NEW.is_skipped);
  IF NEW.is_correct IS DISTINCT FROM expected THEN RAISE EXCEPTION 'Неверный результат проверки ответа' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER validate_attempt_answer BEFORE INSERT ON hanyu.attempt_answer FOR EACH ROW EXECUTE FUNCTION hanyu.validate_attempt_answer();
CREATE FUNCTION hanyu.ensure_confirmed_operation() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  IF EXISTS(SELECT 1 FROM hanyu.sync_operation WHERE id=NEW.id AND status<>'confirmed') THEN
    RAISE EXCEPTION 'Незавершённая операция не может быть зафиксирована' USING ERRCODE='23514';
  END IF;
  RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER ensure_confirmed_operation AFTER INSERT OR UPDATE ON hanyu.sync_operation
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION hanyu.ensure_confirmed_operation();
DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT c.relname,c.relkind FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='hanyu' AND c.relkind IN ('r','p','v','m')
  LOOP
    EXECUTE format('ALTER %s hanyu.%I OWNER TO hanyu_owner',CASE WHEN r.relkind='v' THEN 'VIEW' WHEN r.relkind='m' THEN 'MATERIALIZED VIEW' ELSE 'TABLE' END,r.relname);
  END LOOP;
  FOR r IN SELECT p.oid::regprocedure AS signature FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='hanyu'
  LOOP
    EXECUTE format('ALTER FUNCTION %s OWNER TO hanyu_owner',r.signature);
  END LOOP;
END $$;
REVOKE ALL ON ALL TABLES IN SCHEMA hanyu FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA hanyu FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA hanyu FROM PUBLIC;
GRANT USAGE ON SCHEMA hanyu TO hanyu_api,hanyu_content_admin;
GRANT SELECT ON hanyu.app_role,hanyu.hsk_level,hanyu.task_type,hanyu.word_category,hanyu.study_item TO hanyu_api,hanyu_content_admin;
GRANT SELECT(id,email,display_name,role_code,status,created_at) ON hanyu.app_user TO hanyu_api,hanyu_content_admin;
GRANT SELECT ON hanyu.user_settings TO hanyu_api,hanyu_content_admin;
GRANT UPDATE(display_name) ON hanyu.app_user TO hanyu_api;
GRANT UPDATE(target_level,reminders_enabled,reminder_hour,reminder_minute,time_zone) ON hanyu.user_settings TO hanyu_api;
ALTER TABLE hanyu.app_user ENABLE ROW LEVEL SECURITY;
CREATE POLICY user_own ON hanyu.app_user TO hanyu_api,hanyu_content_admin USING(id=hanyu.current_actor()) WITH CHECK(id=hanyu.current_actor());
ALTER TABLE hanyu.user_settings ENABLE ROW LEVEL SECURITY;
CREATE POLICY settings_own ON hanyu.user_settings TO hanyu_api,hanyu_content_admin USING(user_id=hanyu.current_actor()) WITH CHECK(user_id=hanyu.current_actor());
DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY['content_version','media_asset','word','word_category_link','word_example','character',
    'word_character','lesson','lesson_word','task','task_option','task_token','task_accepted_answer',
    'lesson_task','test_definition','test_section','test_task']
  LOOP
    EXECUTE format('ALTER TABLE hanyu.%I ENABLE ROW LEVEL SECURITY',table_name);
    IF table_name='content_version' THEN
      EXECUTE 'CREATE POLICY content_read ON hanyu.content_version FOR SELECT TO hanyu_api USING(hanyu.can_read_version(id))';
    ELSE
      EXECUTE format('CREATE POLICY content_read ON hanyu.%I FOR SELECT TO hanyu_api USING(hanyu.can_read_version(hanyu.content_record_version(%L,to_jsonb(%I.*))))',table_name,table_name,table_name);
    END IF;
    EXECUTE format('CREATE POLICY content_edit ON hanyu.%I TO hanyu_content_admin USING(hanyu.is_editor()) WITH CHECK(hanyu.is_editor())',table_name);
    EXECUTE format('GRANT SELECT ON hanyu.%I TO hanyu_api',table_name);
    IF table_name='content_version' THEN
      GRANT SELECT,INSERT,DELETE ON hanyu.content_version TO hanyu_content_admin;
      GRANT UPDATE(code,description) ON hanyu.content_version TO hanyu_content_admin;
    ELSE
      EXECUTE format('GRANT SELECT,INSERT,UPDATE,DELETE ON hanyu.%I TO hanyu_content_admin',table_name);
    END IF;
  END LOOP;
  FOREACH table_name IN ARRAY ARRAY['learning_attempt','srs_state','srs_review','sync_operation']
  LOOP
    EXECUTE format('ALTER TABLE hanyu.%I ENABLE ROW LEVEL SECURITY',table_name);
    EXECUTE format('CREATE POLICY progress_own ON hanyu.%I FOR SELECT TO hanyu_api USING(user_id=hanyu.current_actor())',table_name);
    EXECUTE format('GRANT SELECT ON hanyu.%I TO hanyu_api',table_name);
  END LOOP;
  FOREACH table_name IN ARRAY ARRAY['attempt_answer','attempt_result','attempt_section_result']
  LOOP
    EXECUTE format('ALTER TABLE hanyu.%I ENABLE ROW LEVEL SECURITY',table_name);
    EXECUTE format('CREATE POLICY attempt_own ON hanyu.%I FOR SELECT TO hanyu_api USING(EXISTS(SELECT 1 FROM hanyu.learning_attempt a WHERE a.id=%I.attempt_id AND a.user_id=hanyu.current_actor()))',table_name,table_name);
    EXECUTE format('GRANT SELECT ON hanyu.%I TO hanyu_api',table_name);
  END LOOP;
END $$;
GRANT INSERT ON hanyu.study_item TO hanyu_content_admin;
GRANT EXECUTE ON FUNCTION hanyu.current_actor(),hanyu.can_read_version(uuid),hanyu.content_record_version(text,jsonb),hanyu.is_editor() TO hanyu_api,hanyu_content_admin;
GRANT EXECUTE ON FUNCTION hanyu.register_user(uuid,text,text,text),hanyu.authentication_record(text),
  hanyu.begin_attempt(uuid,uuid,uuid,uuid,uuid,timestamptz),hanyu.complete_attempt(uuid,uuid,uuid,jsonb,timestamptz),
  hanyu.add_srs_item(uuid,uuid,timestamptz),hanyu.review_srs(uuid,uuid,uuid,uuid,integer,text,timestamptz),
  hanyu.export_content(uuid) TO hanyu_api;
GRANT EXECUTE ON FUNCTION hanyu.publish_content_version(uuid),hanyu.archive_content_version(uuid),hanyu.delete_draft_version(uuid) TO hanyu_content_admin;
GRANT SELECT ON hanyu.v_my_lesson_progress,hanyu.v_my_attempt_history,hanyu.v_my_srs_queue,hanyu.v_my_statistics TO hanyu_api;
GRANT SELECT ON hanyu.v_task_difficulty TO hanyu_content_admin;
ALTER DEFAULT PRIVILEGES FOR ROLE hanyu_owner IN SCHEMA hanyu REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
