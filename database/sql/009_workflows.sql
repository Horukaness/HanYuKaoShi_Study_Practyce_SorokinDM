CREATE PROCEDURE hanyu.submit_attempt(p_attempt uuid,p_event uuid,p_device uuid,p_answers jsonb,p_completed_at timestamptz)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.complete_attempt(p_attempt,p_event,p_device,p_answers,p_completed_at);
END $$;
ALTER PROCEDURE hanyu.submit_attempt(uuid,uuid,uuid,jsonb,timestamptz) OWNER TO hanyu_owner;
REVOKE ALL ON PROCEDURE hanyu.submit_attempt(uuid,uuid,uuid,jsonb,timestamptz) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE hanyu.submit_attempt(uuid,uuid,uuid,jsonb,timestamptz) TO hanyu_api;
CREATE FUNCTION hanyu.set_attempt_deadline() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  NEW.deadline_at:=CASE WHEN NEW.test_id IS NULL THEN NULL ELSE NEW.started_at+
    make_interval(secs=>(SELECT duration_seconds FROM hanyu.test_definition WHERE id=NEW.test_id)) END;
  RETURN NEW;
END $$;
ALTER FUNCTION hanyu.set_attempt_deadline() OWNER TO hanyu_owner;
REVOKE ALL ON FUNCTION hanyu.set_attempt_deadline() FROM PUBLIC;
CREATE TRIGGER set_attempt_deadline BEFORE INSERT ON hanyu.learning_attempt
FOR EACH ROW EXECUTE FUNCTION hanyu.set_attempt_deadline();
CREATE FUNCTION hanyu.validate_finished_result() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  IF NEW.status='completed' AND NOT EXISTS(SELECT 1 FROM hanyu.attempt_result WHERE attempt_id=NEW.id) THEN
    RAISE EXCEPTION 'У завершённой попытки отсутствует результат' USING ERRCODE='23514';
  END IF;
  RETURN NULL;
END $$;
ALTER FUNCTION hanyu.validate_finished_result() OWNER TO hanyu_owner;
REVOKE ALL ON FUNCTION hanyu.validate_finished_result() FROM PUBLIC;
CREATE CONSTRAINT TRIGGER validate_finished_result AFTER INSERT OR UPDATE ON hanyu.learning_attempt
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION hanyu.validate_finished_result();
