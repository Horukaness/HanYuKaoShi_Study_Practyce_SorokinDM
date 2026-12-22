SELECT u.email AS learner,coalesce(l.title,t.title) AS material,a.status
FROM hanyu.learning_attempt a
JOIN hanyu.app_user u ON u.id=a.user_id
LEFT JOIN hanyu.lesson l ON l.id=a.lesson_id
LEFT JOIN hanyu.test_definition t ON t.id=a.test_id
LEFT JOIN hanyu.attempt_result r ON r.attempt_id=a.id
WHERE (a.status='completed')<>(r.attempt_id IS NOT NULL);

SELECT t.prompt,count(*) FILTER(WHERE NOT r.is_correct) AS errors,
       count(*) AS answers,
       round(100.0*count(*) FILTER(WHERE NOT r.is_correct)/count(*),2) AS error_percent
FROM hanyu.task t
JOIN (
  SELECT aa.task_id,aa.is_correct,a.completed_at FROM hanyu.attempt_answer aa
  JOIN hanyu.learning_attempt a ON a.id=aa.attempt_id WHERE a.status='completed'
  UNION ALL SELECT task_id,is_correct,completed_at FROM hanyu.exercise_result
) r ON r.task_id=t.id
WHERE r.completed_at>=date_trunc('month',current_date)-interval '1 month'
  AND r.completed_at<date_trunc('month',current_date)
GROUP BY t.id,t.prompt
ORDER BY error_percent DESC,answers DESC,t.id
LIMIT 5;

SELECT u.display_name,u.email,count(a.id) AS attempts,
       round(avg(100.0*r.score/r.max_score),2) AS average_percent
FROM hanyu.app_user u
JOIN hanyu.learning_attempt a ON a.user_id=u.id AND a.status='completed'
JOIN hanyu.attempt_result r ON r.attempt_id=a.id
GROUP BY u.id,u.display_name
ORDER BY attempts DESC,u.id;

EXPLAIN (ANALYZE,BUFFERS)
SELECT status,completed_at FROM hanyu.learning_attempt
WHERE user_id=(SELECT id FROM hanyu.app_user
               WHERE email='learner@hanyukaoshi.local')
  AND status='completed'
ORDER BY completed_at DESC LIMIT 20;
