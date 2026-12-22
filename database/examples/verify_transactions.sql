
CREATE TEMP TABLE report_context AS
SELECT gen_random_uuid() AS attempt_id,gen_random_uuid() AS event_id,
       gen_random_uuid() AS device_id,u.id AS user_id,l.id AS lesson_id
FROM hanyu.app_user u CROSS JOIN hanyu.lesson l
JOIN hanyu.content_version v ON v.id=l.content_version_id
WHERE u.email='learner@hanyukaoshi.local'
  AND l.stable_key='politeness' AND v.code='hanyu-1';
GRANT SELECT ON report_context TO hanyu_api;
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT set_config('hanyu.user_id',user_id::text,true) IS NOT NULL FROM report_context;
SET LOCAL ROLE hanyu_api;
SELECT hanyu.begin_attempt(attempt_id,user_id,device_id,lesson_id,NULL,transaction_timestamp()) FROM report_context;
SELECT 'START|'||a.status||'|'||current_setting('transaction_isolation')
FROM hanyu.learning_attempt a JOIN report_context c ON c.attempt_id=a.id;
DO $$DECLARE c record;BEGIN
  SELECT * INTO STRICT c FROM report_context;
  CALL hanyu.submit_attempt(c.attempt_id,c.event_id,c.device_id,'[]'::jsonb,transaction_timestamp());
END $$;
SELECT 'FIRST|'||a.status||'|'||(SELECT count(*) FROM hanyu.attempt_result r WHERE r.attempt_id=c.attempt_id)||'|'||(SELECT count(*) FROM hanyu.sync_operation s WHERE s.id=c.event_id)
FROM hanyu.learning_attempt a JOIN report_context c ON c.attempt_id=a.id;
DO $$DECLARE c record;BEGIN
  SELECT * INTO STRICT c FROM report_context;
  CALL hanyu.submit_attempt(c.attempt_id,c.event_id,c.device_id,'[]'::jsonb,transaction_timestamp());
END $$;
SELECT 'REPEAT|'||a.status||'|'||(SELECT count(*) FROM hanyu.attempt_result r WHERE r.attempt_id=c.attempt_id)||'|'||(SELECT count(*) FROM hanyu.sync_operation s WHERE s.id=c.event_id)
FROM hanyu.learning_attempt a JOIN report_context c ON c.attempt_id=a.id;
ROLLBACK;
SELECT 'ROLLBACK|'||(SELECT count(*) FROM hanyu.learning_attempt a WHERE a.id=c.attempt_id)||'|'||(SELECT count(*) FROM hanyu.attempt_result r WHERE r.attempt_id=c.attempt_id)||'|'||(SELECT count(*) FROM hanyu.sync_operation s WHERE s.id=c.event_id)
FROM report_context c;
