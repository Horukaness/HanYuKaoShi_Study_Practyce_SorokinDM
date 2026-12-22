CREATE OR REPLACE FUNCTION hanyu.grade_task(p_task uuid,p_option uuid,p_text text,p_skipped boolean)
RETURNS boolean LANGUAGE plpgsql STABLE SET search_path=hanyu,pg_temp AS $$
DECLARE answer_kind text; expected text;
BEGIN
  IF p_skipped THEN RETURN false; END IF;
  SELECT tt.answer_kind INTO answer_kind FROM hanyu.task t JOIN hanyu.task_type tt ON tt.code=t.type_code WHERE t.id=p_task;
  IF answer_kind='choice' THEN
    RETURN coalesce((SELECT is_correct FROM hanyu.task_option WHERE id=p_option AND task_id=p_task),false);
  ELSIF answer_kind='sentence' THEN
    SELECT string_agg(text_value,'' ORDER BY correct_position) INTO expected FROM hanyu.task_token WHERE task_id=p_task;
    RETURN expected IS NOT NULL AND regexp_replace(coalesce(p_text,''),'\s+','','g')=regexp_replace(expected,'\s+','','g');
  ELSIF answer_kind='text' THEN
    RETURN EXISTS (SELECT 1 FROM hanyu.task_accepted_answer WHERE task_id=p_task AND
      regexp_replace(text_value,'\s+','','g')=regexp_replace(coalesce(p_text,''),'\s+','','g'));
  END IF;
  RETURN false;
END $$;
CREATE OR REPLACE FUNCTION hanyu.attempt_tasks(p_attempt uuid)
RETURNS TABLE(task_id uuid,section_id uuid,task_position integer,weight numeric)
LANGUAGE sql STABLE SET search_path=hanyu,pg_temp AS $$
  SELECT lt.task_id,NULL::uuid,lt.position,1::numeric FROM hanyu.learning_attempt a
    JOIN hanyu.lesson_task lt ON lt.lesson_id=a.lesson_id WHERE a.id=p_attempt
  UNION ALL
  SELECT tt.task_id,tt.section_id,tt.position,tt.weight FROM hanyu.learning_attempt a
    JOIN hanyu.test_section s ON s.test_id=a.test_id JOIN hanyu.test_task tt ON tt.section_id=s.id WHERE a.id=p_attempt
$$;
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
    WHERE s.test_id=p_test AND (s.code='listening' OR t.skill='listening') AND (m.id IS NULL OR m.kind<>'audio')) THEN
    RAISE EXCEPTION 'Отсутствует обязательная аудиозапись' USING ERRCODE='23514';
  END IF;
END $$;
CREATE OR REPLACE FUNCTION hanyu.begin_attempt(p_id uuid,p_user uuid,p_device uuid,p_lesson uuid,p_test uuid,p_started_at timestamptz)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE version_id uuid; duration_value integer; existing hanyu.learning_attempt;
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  IF num_nonnulls(p_lesson,p_test)<>1 OR p_started_at IS NULL OR p_device IS NULL THEN
    RAISE EXCEPTION 'Неверные параметры попытки' USING ERRCODE='22023';
  END IF;
  SELECT * INTO existing FROM hanyu.learning_attempt WHERE id=p_id;
  IF FOUND THEN
    IF existing.user_id<>p_user OR existing.device_id<>p_device OR existing.lesson_id IS DISTINCT FROM p_lesson OR
      existing.test_id IS DISTINCT FROM p_test OR existing.started_at<>p_started_at THEN
      RAISE EXCEPTION 'UUID попытки уже использован с другими данными' USING ERRCODE='23505';
    END IF;
    RETURN p_id;
  END IF;
  IF p_lesson IS NOT NULL THEN
    SELECT l.content_version_id INTO version_id FROM hanyu.lesson l WHERE l.id=p_lesson AND l.is_enabled;
  ELSE
    SELECT content_version_id,duration_seconds INTO version_id,duration_value FROM hanyu.test_definition WHERE id=p_test AND is_active;
    IF version_id IS NOT NULL THEN PERFORM hanyu.validate_test(p_test); END IF;
  END IF;
  IF version_id IS NULL OR NOT EXISTS (SELECT 1 FROM hanyu.content_version WHERE id=version_id AND status IN ('published','archived')) THEN
    RAISE EXCEPTION 'Материалы недоступны для начала попытки' USING ERRCODE='23514';
  END IF;
  INSERT INTO hanyu.learning_attempt(id,user_id,content_version_id,lesson_id,test_id,device_id,started_at,deadline_at)
    VALUES(p_id,p_user,version_id,p_lesson,p_test,p_device,p_started_at,
      CASE WHEN duration_value IS NULL THEN NULL ELSE p_started_at+make_interval(secs=>duration_value) END);
  RETURN p_id;
END $$;
CREATE OR REPLACE FUNCTION hanyu.begin_sync_operation(p_id uuid,p_user uuid,p_device uuid,p_type text,p_payload jsonb,p_occurred_at timestamptz)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE fingerprint text; existing hanyu.sync_operation;
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  IF p_id IS NULL OR p_device IS NULL OR p_occurred_at IS NULL THEN RAISE EXCEPTION 'Не заполнены реквизиты события' USING ERRCODE='22023'; END IF;
  fingerprint:=encode(sha256(convert_to(p_payload::text,'UTF8')),'hex');
  INSERT INTO hanyu.sync_operation(id,user_id,device_id,operation_type,payload_sha256,occurred_at,status)
    VALUES(p_id,p_user,p_device,p_type,fingerprint,p_occurred_at,'processing') ON CONFLICT (id) DO NOTHING;
  IF FOUND THEN RETURN true; END IF;
  SELECT * INTO STRICT existing FROM hanyu.sync_operation WHERE id=p_id FOR UPDATE;
  IF existing.user_id<>p_user OR existing.device_id<>p_device OR existing.operation_type<>p_type OR
    existing.payload_sha256<>fingerprint OR existing.occurred_at<>p_occurred_at THEN
    RAISE EXCEPTION 'UUID события уже использован с другими данными' USING ERRCODE='23505';
  END IF;
  IF existing.status<>'confirmed' THEN RAISE EXCEPTION 'Событие ещё не подтверждено' USING ERRCODE='40001'; END IF;
  RETURN false;
END $$;
CREATE OR REPLACE FUNCTION hanyu.complete_attempt(p_attempt uuid,p_event uuid,p_device uuid,p_answers jsonb,p_completed_at timestamptz)
RETURNS hanyu.attempt_result LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE a hanyu.learning_attempt; entry jsonb; task_record record; answer_kind text; option_value uuid;
  text_value text; skipped boolean; answered_at_value timestamptz; effective_time timestamptz;
  correct_total integer; total integer; score_value numeric; max_value numeric; recommended smallint;
  level_number integer; level_correct integer; skill_min integer; result_row hanyu.attempt_result;
BEGIN
  SELECT * INTO STRICT a FROM hanyu.learning_attempt WHERE id=p_attempt;
  PERFORM hanyu.assert_actor(a.user_id);
  IF p_device<>a.device_id OR p_completed_at IS NULL OR p_completed_at<a.started_at OR jsonb_typeof(p_answers)<>'array' THEN
    RAISE EXCEPTION 'Неверные данные завершения' USING ERRCODE='22023';
  END IF;
  IF NOT hanyu.begin_sync_operation(p_event,a.user_id,p_device,'complete_attempt',
    jsonb_build_object('attemptId',p_attempt,'answers',p_answers,'completedAt',p_completed_at),p_completed_at) THEN
    SELECT * INTO STRICT result_row FROM hanyu.attempt_result WHERE attempt_id=p_attempt;
    RETURN result_row;
  END IF;
  SELECT * INTO STRICT a FROM hanyu.learning_attempt WHERE id=p_attempt FOR UPDATE;
  IF a.status<>'in_progress' THEN RAISE EXCEPTION 'Попытка уже завершена другим событием' USING ERRCODE='23514'; END IF;
  effective_time:=CASE WHEN a.deadline_at IS NULL THEN p_completed_at ELSE least(p_completed_at,a.deadline_at) END;
  IF EXISTS (SELECT 1 FROM jsonb_array_elements(p_answers) x GROUP BY x->>'taskId' HAVING count(*)>1) OR
    EXISTS (SELECT 1 FROM jsonb_array_elements(p_answers) x WHERE NOT EXISTS
      (SELECT 1 FROM hanyu.attempt_tasks(p_attempt) q WHERE q.task_id=(x->>'taskId')::uuid)) THEN
    RAISE EXCEPTION 'Ответы содержат неизвестные или повторяющиеся задания' USING ERRCODE='23514';
  END IF;
  FOR task_record IN SELECT q.task_id,tt.answer_kind FROM hanyu.attempt_tasks(p_attempt) q
    JOIN hanyu.task t ON t.id=q.task_id JOIN hanyu.task_type tt ON tt.code=t.type_code
  LOOP
    SELECT value INTO entry FROM jsonb_array_elements(p_answers) WHERE (value->>'taskId')::uuid=task_record.task_id;
    skipped:=entry IS NULL OR coalesce((entry->>'skipped')::boolean,false);
    answered_at_value:=coalesce((entry->>'answeredAt')::timestamptz,effective_time);
    IF a.deadline_at IS NOT NULL AND answered_at_value>a.deadline_at THEN skipped:=true; answered_at_value:=effective_time; END IF;
    option_value:=CASE WHEN skipped THEN NULL ELSE (entry->>'optionId')::uuid END;
    text_value:=CASE WHEN skipped THEN NULL ELSE entry->>'text' END;
    IF NOT skipped AND ((task_record.answer_kind='choice' AND (option_value IS NULL OR text_value IS NOT NULL)) OR
      (task_record.answer_kind<>'choice' AND (text_value IS NULL OR option_value IS NOT NULL))) THEN
      RAISE EXCEPTION 'Формат ответа не соответствует типу задания' USING ERRCODE='23514';
    END IF;
    IF answered_at_value<a.started_at OR answered_at_value>effective_time THEN RAISE EXCEPTION 'Неверное время ответа' USING ERRCODE='23514'; END IF;
    INSERT INTO hanyu.attempt_answer(attempt_id,task_id,selected_option_id,text_answer,is_skipped,is_correct,answered_at)
      VALUES(p_attempt,task_record.task_id,option_value,text_value,skipped,
        hanyu.grade_task(task_record.task_id,option_value,text_value,skipped),answered_at_value);
  END LOOP;
  SELECT count(*),count(*) FILTER(WHERE is_correct) INTO total,correct_total FROM hanyu.attempt_answer WHERE attempt_id=p_attempt;
  IF total=0 THEN RAISE EXCEPTION 'В попытке нет заданий' USING ERRCODE='23514'; END IF;
  IF a.test_id IS NULL THEN
    max_value:=100; score_value:=round(correct_total::numeric/total*100,2);
  ELSE
    SELECT coalesce(sum(round(s.max_score*(
      SELECT coalesce(sum(tt.weight) FILTER(WHERE aa.is_correct),0)/sum(tt.weight)
      FROM hanyu.test_task tt JOIN hanyu.attempt_answer aa ON aa.task_id=tt.task_id AND aa.attempt_id=p_attempt
      WHERE tt.section_id=s.id),2)),0),sum(s.max_score)
      INTO score_value,max_value FROM hanyu.test_section s WHERE s.test_id=a.test_id;
    score_value:=round(score_value,2);
    IF (SELECT kind FROM hanyu.test_definition WHERE id=a.test_id)='diagnostic' THEN
      recommended:=1;
      FOR level_number IN 1..2 LOOP
        SELECT count(*) FILTER(WHERE aa.is_correct) INTO level_correct FROM hanyu.attempt_answer aa JOIN hanyu.task t ON t.id=aa.task_id
          WHERE aa.attempt_id=p_attempt AND t.hsk_level_id=level_number;
        SELECT min(n) INTO skill_min FROM (
          SELECT count(*) FILTER(WHERE aa.is_correct) n FROM hanyu.attempt_answer aa JOIN hanyu.task t ON t.id=aa.task_id
          WHERE aa.attempt_id=p_attempt AND t.hsk_level_id=level_number GROUP BY t.skill) s;
        EXIT WHEN level_correct<4 OR skill_min<1;
        recommended:=level_number+1;
      END LOOP;
    END IF;
  END IF;
  INSERT INTO hanyu.attempt_result(attempt_id,correct_count,question_count,score,max_score,recommended_level,rubric_version)
    VALUES(p_attempt,correct_total,total,score_value,max_value,recommended,'training-v1') RETURNING * INTO result_row;
  IF a.test_id IS NOT NULL THEN
    INSERT INTO hanyu.attempt_section_result(attempt_id,section_id,correct_count,question_count,score,max_score)
      SELECT p_attempt,s.id,count(*) FILTER(WHERE aa.is_correct),count(*),
        round(s.max_score*coalesce(sum(tt.weight) FILTER(WHERE aa.is_correct),0)/sum(tt.weight),2),s.max_score
      FROM hanyu.test_section s JOIN hanyu.test_task tt ON tt.section_id=s.id
        JOIN hanyu.attempt_answer aa ON aa.task_id=tt.task_id AND aa.attempt_id=p_attempt
      WHERE s.test_id=a.test_id GROUP BY s.id,s.max_score;
  END IF;
  UPDATE hanyu.learning_attempt SET status='completed',completed_at=effective_time WHERE id=p_attempt;
  UPDATE hanyu.sync_operation SET status='confirmed' WHERE id=p_event;
  RETURN result_row;
END $$;
CREATE OR REPLACE FUNCTION hanyu.add_srs_item(p_user uuid,p_item uuid,p_due_at timestamptz) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  IF p_due_at IS NULL OR NOT EXISTS (
    SELECT 1 FROM hanyu.content_version v WHERE v.status='published' AND
      (EXISTS (SELECT 1 FROM hanyu.word w WHERE w.content_version_id=v.id AND w.item_id=p_item) OR
       EXISTS (SELECT 1 FROM hanyu.character c WHERE c.content_version_id=v.id AND c.item_id=p_item))) THEN
    RAISE EXCEPTION 'Учебный элемент недоступен' USING ERRCODE='23514';
  END IF;
  INSERT INTO hanyu.srs_state(user_id,item_id,due_at) VALUES(p_user,p_item,p_due_at) ON CONFLICT DO NOTHING;
END $$;
CREATE OR REPLACE FUNCTION hanyu.review_srs(p_event uuid,p_user uuid,p_device uuid,p_item uuid,p_revision integer,p_rating text,p_reviewed_at timestamptz)
RETURNS hanyu.srs_review LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE state hanyu.srs_state; outcome hanyu.srs_review; interval_value numeric; ease_value numeric; successes integer; next_due timestamptz;
BEGIN
  PERFORM hanyu.assert_actor(p_user);
  IF p_rating NOT IN ('again','hard','good','easy') OR p_revision<0 OR p_reviewed_at IS NULL THEN RAISE EXCEPTION 'Неверная самооценка' USING ERRCODE='22023'; END IF;
  IF NOT hanyu.begin_sync_operation(p_event,p_user,p_device,'srs_review',
    jsonb_build_object('itemId',p_item,'revision',p_revision,'rating',p_rating,'reviewedAt',p_reviewed_at),p_reviewed_at) THEN
    SELECT * INTO STRICT outcome FROM hanyu.srs_review WHERE id=p_event;
    RETURN outcome;
  END IF;
  SELECT * INTO STRICT state FROM hanyu.srs_state WHERE user_id=p_user AND item_id=p_item FOR UPDATE;
  IF state.revision<>p_revision OR state.due_at>p_reviewed_at THEN RAISE EXCEPTION 'Состояние повторения изменилось' USING ERRCODE='40001'; END IF;
  interval_value:=state.interval_days; ease_value:=state.ease_factor; successes:=state.successful_reviews;
  CASE p_rating
    WHEN 'again' THEN interval_value:=0; ease_value:=ease_value-0.2; successes:=0;
    WHEN 'hard' THEN interval_value:=CASE WHEN interval_value=0 THEN 0.5 ELSE greatest(0.5,interval_value*1.2) END; ease_value:=ease_value-0.15; successes:=successes+1;
    WHEN 'good' THEN interval_value:=CASE WHEN successes=0 THEN 1 WHEN successes=1 THEN 3 ELSE greatest(interval_value+1,interval_value*ease_value) END; successes:=successes+1;
    WHEN 'easy' THEN interval_value:=CASE WHEN interval_value=0 THEN 4 ELSE greatest(interval_value+1,interval_value*ease_value*1.3) END; ease_value:=ease_value+0.15; successes:=successes+1;
  END CASE;
  interval_value:=least(3650,greatest(0,interval_value)); ease_value:=least(3,greatest(1.3,ease_value));
  next_due:=p_reviewed_at+make_interval(mins=>CASE WHEN p_rating='again' THEN 10 ELSE round(interval_value*1440)::integer END);
  UPDATE hanyu.srs_state SET due_at=next_due,interval_days=interval_value,ease_factor=ease_value,
    successful_reviews=successes,review_count=review_count+1,revision=revision+1,last_reviewed_at=p_reviewed_at
    WHERE user_id=p_user AND item_id=p_item;
  INSERT INTO hanyu.srs_review(id,user_id,item_id,expected_revision,rating,reviewed_at,next_due_at,next_interval_days,next_ease_factor,revision_after)
    VALUES(p_event,p_user,p_item,p_revision,p_rating,p_reviewed_at,next_due,interval_value,ease_value,p_revision+1) RETURNING * INTO outcome;
  UPDATE hanyu.sync_operation SET status='confirmed' WHERE id=p_event;
  RETURN outcome;
END $$;
