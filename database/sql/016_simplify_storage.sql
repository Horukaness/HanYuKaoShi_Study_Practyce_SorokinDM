DROP FUNCTION hanyu.save_user_settings(uuid,uuid,uuid,integer,smallint,boolean,smallint,smallint,text,timestamptz);

CREATE FUNCTION hanyu.save_user_settings(p_event uuid,p_user uuid,p_device uuid,p_revision integer,
  p_level smallint,p_enabled boolean,p_hour smallint,p_minute smallint,p_zone text,p_changed_at timestamptz)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE settings hanyu.user_settings;
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  IF p_revision IS NULL OR p_revision<0 OR p_enabled IS NULL OR p_hour IS NULL OR p_minute IS NULL OR
    p_zone IS NULL OR p_changed_at IS NULL THEN RAISE EXCEPTION 'Не заполнены настройки' USING ERRCODE='22023'; END IF;
  IF NOT hanyu.begin_sync_operation(p_event,p_user,p_device,'update_settings',jsonb_build_object(
    'revision',p_revision,'targetLevel',p_level,'enabled',p_enabled,'hour',p_hour,'minute',p_minute,'timeZone',p_zone),p_changed_at) THEN
    RETURN p_revision+1;
  END IF;
  SELECT * INTO STRICT settings FROM hanyu.user_settings WHERE user_id=p_user FOR UPDATE;
  IF settings.revision<>p_revision THEN RAISE EXCEPTION 'Настройки изменились на другом устройстве' USING ERRCODE='40001'; END IF;
  UPDATE hanyu.user_settings SET target_level=p_level,reminders_enabled=p_enabled,reminder_hour=p_hour,
    reminder_minute=p_minute,time_zone=p_zone,revision=revision+1 WHERE user_id=p_user;
  UPDATE hanyu.sync_operation SET status='confirmed' WHERE id=p_event;
  RETURN p_revision+1;
END $$;
ALTER FUNCTION hanyu.save_user_settings(uuid,uuid,uuid,integer,smallint,boolean,smallint,smallint,text,timestamptz) OWNER TO hanyu_owner;
REVOKE ALL ON FUNCTION hanyu.save_user_settings(uuid,uuid,uuid,integer,smallint,boolean,smallint,smallint,text,timestamptz) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION hanyu.save_user_settings(uuid,uuid,uuid,integer,smallint,boolean,smallint,smallint,text,timestamptz) TO hanyu_api;

CREATE OR REPLACE FUNCTION hanyu.export_user_progress(p_user uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  RETURN jsonb_build_object('schemaVersion',2,'userId',p_user,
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
    'confirmedEvents',(SELECT coalesce(jsonb_agg(id ORDER BY id),'[]') FROM hanyu.sync_operation WHERE user_id=p_user AND status='confirmed'));
END $$;

DO $$
DECLARE item record;
BEGIN
  FOR item IN SELECT t.tgname,c.relname FROM pg_trigger t
    JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_namespace n ON n.oid=c.relnamespace
    JOIN pg_proc p ON p.oid=t.tgfoid
    WHERE n.nspname='hanyu' AND p.proname='audit_change' AND NOT t.tgisinternal LOOP
    EXECUTE format('DROP TRIGGER %I ON hanyu.%I',item.tgname,item.relname);
  END LOOP;
END $$;
DROP FUNCTION hanyu.audit_change();
DROP TABLE hanyu.audit_log;
DROP TABLE hanyu.settings_change;
