BEGIN ISOLATION LEVEL SERIALIZABLE;
DO $$
DECLARE
  p_user_id uuid;
  p_lesson_id uuid;
  p_attempt_id uuid:=gen_random_uuid();
  p_event_id uuid:=gen_random_uuid();
  p_device_id uuid:=gen_random_uuid();
  p_started_at timestamptz:=clock_timestamp();
BEGIN
  SELECT id INTO STRICT p_user_id FROM hanyu.app_user
  WHERE email='learner@hanyukaoshi.local';
  SELECT l.id INTO STRICT p_lesson_id
  FROM hanyu.lesson l
  JOIN hanyu.content_version v ON v.id=l.content_version_id
  WHERE l.stable_key='politeness' AND v.code='hanyu-1';
  PERFORM set_config('hanyu.user_id',p_user_id::text,true);
  SET LOCAL ROLE hanyu_api;
  PERFORM hanyu.begin_attempt(p_attempt_id,p_user_id,p_device_id,
    p_lesson_id,NULL,p_started_at);
  CALL hanyu.submit_attempt(p_attempt_id,p_event_id,p_device_id,
    '[]'::jsonb,clock_timestamp());
END $$;
COMMIT;
