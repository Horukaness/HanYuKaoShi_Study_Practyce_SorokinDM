CREATE VIEW hanyu.v_lesson_progress AS
SELECT u.id AS user_id,l.id AS lesson_id,l.content_version_id,l.hsk_level_id,l.title,
  count(lt.task_id)::integer AS required_tasks,
  count(lt.task_id) FILTER(WHERE EXISTS (
    SELECT 1 FROM hanyu.learning_attempt a JOIN hanyu.attempt_answer aa ON aa.attempt_id=a.id
    WHERE a.user_id=u.id AND a.lesson_id=l.id AND a.status='completed' AND aa.task_id=lt.task_id AND aa.is_correct
  ))::integer AS completed_tasks
FROM hanyu.app_user u CROSS JOIN hanyu.lesson l
  LEFT JOIN hanyu.lesson_task lt ON lt.lesson_id=l.id
WHERE l.is_enabled AND hanyu.can_read_version(l.content_version_id)
GROUP BY u.id,l.id;
CREATE VIEW hanyu.v_my_lesson_progress AS
SELECT *,required_tasks>0 AND completed_tasks=required_tasks AS is_completed
FROM hanyu.v_lesson_progress WHERE user_id=hanyu.current_actor();
CREATE VIEW hanyu.v_my_attempt_history AS
SELECT a.id AS attempt_id,a.user_id,a.content_version_id,v.code AS content_version,
  a.lesson_id,a.test_id,coalesce(l.title,t.title) AS title,t.kind AS test_kind,
  coalesce(l.hsk_level_id,t.hsk_level_id) AS hsk_level_id,a.started_at,a.completed_at,
  r.correct_count,r.question_count,r.score,r.max_score,r.recommended_level,r.rubric_version
FROM hanyu.learning_attempt a JOIN hanyu.content_version v ON v.id=a.content_version_id
  JOIN hanyu.attempt_result r ON r.attempt_id=a.id
  LEFT JOIN hanyu.lesson l ON l.id=a.lesson_id LEFT JOIN hanyu.test_definition t ON t.id=a.test_id
WHERE a.user_id=hanyu.current_actor() AND a.status='completed';
CREATE VIEW hanyu.v_my_srs_queue AS
SELECT s.*,i.kind,i.stable_key FROM hanyu.srs_state s JOIN hanyu.study_item i ON i.id=s.item_id
WHERE s.user_id=hanyu.current_actor() AND s.due_at<=now();
CREATE VIEW hanyu.v_my_statistics AS
SELECT u.id AS user_id,
  (SELECT count(*) FROM hanyu.learning_attempt a WHERE a.user_id=u.id AND a.status='completed') AS completed_attempts,
  (SELECT count(*) FROM hanyu.v_lesson_progress p WHERE p.user_id=u.id AND p.required_tasks>0 AND p.completed_tasks=p.required_tasks) AS completed_lessons,
  (SELECT count(*) FROM hanyu.srs_state s JOIN hanyu.study_item i ON i.id=s.item_id WHERE s.user_id=u.id AND i.kind='word') AS learning_words,
  (SELECT count(*) FROM hanyu.srs_state s JOIN hanyu.study_item i ON i.id=s.item_id WHERE s.user_id=u.id AND i.kind='character') AS learning_characters,
  (SELECT count(*) FROM hanyu.srs_state s WHERE s.user_id=u.id AND s.due_at<=now()) AS due_reviews,
  (SELECT count(*) FROM hanyu.srs_review sr WHERE sr.user_id=u.id) AS completed_reviews
FROM hanyu.app_user u WHERE u.id=hanyu.current_actor();
CREATE VIEW hanyu.v_task_difficulty AS
SELECT t.id AS task_id,t.hsk_level_id,t.skill,t.prompt,count(aa.id) AS answers,
  count(aa.id) FILTER(WHERE NOT aa.is_correct) AS errors,
  round(100.0*count(aa.id) FILTER(WHERE NOT aa.is_correct)/nullif(count(aa.id),0),2) AS error_percent
FROM hanyu.task t JOIN hanyu.attempt_answer aa ON aa.task_id=t.id
  JOIN hanyu.learning_attempt a ON a.id=aa.attempt_id
WHERE a.status='completed' GROUP BY t.id;
CREATE FUNCTION hanyu.refresh_daily_activity(p_date date) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE affected integer; starts_at timestamptz; ends_at timestamptz;
BEGIN
  IF p_date IS NULL THEN RAISE EXCEPTION 'Дата не указана' USING ERRCODE='22023'; END IF;
  PERFORM pg_advisory_xact_lock(193712,p_date-DATE '2000-01-01');
  starts_at:=p_date::timestamp AT TIME ZONE 'Europe/Moscow';
  ends_at:=(p_date+1)::timestamp AT TIME ZONE 'Europe/Moscow';
  WITH attempts AS (
    SELECT a.user_id,count(*)::integer AS completed_attempts,sum(r.correct_count)::integer AS correct_answers,
      sum(r.question_count)::integer AS total_answers FROM hanyu.learning_attempt a
    JOIN hanyu.attempt_result r ON r.attempt_id=a.id
    WHERE a.status='completed' AND a.completed_at>=starts_at AND a.completed_at<ends_at GROUP BY a.user_id
  ), reviews AS (
    SELECT user_id,count(*)::integer AS srs_reviews FROM hanyu.srs_review
    WHERE reviewed_at>=starts_at AND reviewed_at<ends_at GROUP BY user_id
  )
  INSERT INTO hanyu.daily_activity_report(activity_date,user_id,completed_attempts,correct_answers,total_answers,srs_reviews)
  SELECT p_date,coalesce(a.user_id,r.user_id),coalesce(a.completed_attempts,0),coalesce(a.correct_answers,0),
    coalesce(a.total_answers,0),coalesce(r.srs_reviews,0) FROM attempts a FULL JOIN reviews r ON r.user_id=a.user_id
  ON CONFLICT (activity_date,user_id) DO UPDATE SET completed_attempts=excluded.completed_attempts,
    correct_answers=excluded.correct_answers,total_answers=excluded.total_answers,srs_reviews=excluded.srs_reviews,refreshed_at=now();
  GET DIAGNOSTICS affected=ROW_COUNT;
  RETURN affected;
END $$;
