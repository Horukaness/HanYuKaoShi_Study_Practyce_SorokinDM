CREATE FUNCTION hanyu.content_payload(p_version uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=hanyu,pg_temp AS $$
SELECT jsonb_build_object(
  'schemaVersion',1,
  'contentVersion',(SELECT jsonb_build_object('id',id,'code',code,'description',description) FROM hanyu.content_version WHERE id=p_version),
  'hskLevels',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.hsk_level x),
  'taskTypes',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.code),'[]') FROM hanyu.task_type x WHERE EXISTS(SELECT 1 FROM hanyu.task t WHERE t.content_version_id=p_version AND t.type_code=x.code)),
  'wordCategories',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.code),'[]') FROM hanyu.word_category x WHERE EXISTS(SELECT 1 FROM hanyu.word_category_link l JOIN hanyu.word w ON w.id=l.word_id WHERE w.content_version_id=p_version AND l.category_code=x.code)),
  'studyItems',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.study_item x WHERE
    EXISTS(SELECT 1 FROM hanyu.word w WHERE w.item_id=x.id AND w.content_version_id=p_version) OR
    EXISTS(SELECT 1 FROM hanyu.character c WHERE c.item_id=x.id AND c.content_version_id=p_version)),
  'words',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.word x WHERE x.content_version_id=p_version),
  'characters',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.character x WHERE x.content_version_id=p_version),
  'wordExamples',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.word_example x JOIN hanyu.word w ON w.id=x.word_id WHERE w.content_version_id=p_version),
  'wordCategoryLinks',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.word_id,x.category_code),'[]') FROM hanyu.word_category_link x JOIN hanyu.word w ON w.id=x.word_id WHERE w.content_version_id=p_version),
  'wordCharacters',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.word_id,x.position),'[]') FROM hanyu.word_character x JOIN hanyu.word w ON w.id=x.word_id WHERE w.content_version_id=p_version),
  'lessons',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.lesson x WHERE x.content_version_id=p_version AND x.is_enabled),
  'lessonWords',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.lesson_id,x.position),'[]') FROM hanyu.lesson_word x JOIN hanyu.lesson l ON l.id=x.lesson_id WHERE l.content_version_id=p_version AND l.is_enabled),
  'lessonTasks',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.lesson_id,x.position),'[]') FROM hanyu.lesson_task x JOIN hanyu.lesson l ON l.id=x.lesson_id WHERE l.content_version_id=p_version AND l.is_enabled),
  'tasks',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.task x WHERE x.content_version_id=p_version),
  'options',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.task_id,x.position),'[]') FROM hanyu.task_option x JOIN hanyu.task t ON t.id=x.task_id WHERE t.content_version_id=p_version),
  'tokens',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.task_id,x.correct_position),'[]') FROM hanyu.task_token x JOIN hanyu.task t ON t.id=x.task_id WHERE t.content_version_id=p_version),
  'acceptedAnswers',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.task_id,x.text_value),'[]') FROM hanyu.task_accepted_answer x JOIN hanyu.task t ON t.id=x.task_id WHERE t.content_version_id=p_version),
  'tests',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.test_definition x WHERE x.content_version_id=p_version AND x.is_active),
  'sections',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.test_id,x.position),'[]') FROM hanyu.test_section x JOIN hanyu.test_definition t ON t.id=x.test_id WHERE t.content_version_id=p_version AND t.is_active),
  'testTasks',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.section_id,x.position),'[]') FROM hanyu.test_task x JOIN hanyu.test_section s ON s.id=x.section_id JOIN hanyu.test_definition t ON t.id=s.test_id WHERE t.content_version_id=p_version AND t.is_active),
  'media',(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.id),'[]') FROM hanyu.media_asset x WHERE x.content_version_id=p_version)
)
$$;
CREATE FUNCTION hanyu.publish_content_version(p_version uuid) RETURNS text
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
    IF t.skill='listening' AND NOT EXISTS (SELECT 1 FROM hanyu.media_asset WHERE id=t.media_asset_id AND kind='audio') THEN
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
CREATE FUNCTION hanyu.can_read_version(p_version uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
  SELECT EXISTS (SELECT 1 FROM hanyu.content_version WHERE id=p_version AND status='published')
    OR EXISTS (SELECT 1 FROM hanyu.learning_attempt WHERE content_version_id=p_version AND user_id=hanyu.current_actor())
$$;
CREATE FUNCTION hanyu.export_content(p_version uuid) RETURNS text
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.assert_actor(hanyu.current_actor());
  IF NOT hanyu.can_read_version(p_version) THEN RAISE EXCEPTION 'Версия недоступна' USING ERRCODE='42501'; END IF;
  RETURN hanyu.content_payload(p_version)::text;
END $$;
CREATE FUNCTION hanyu.archive_content_version(p_version uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.assert_editor();
  UPDATE hanyu.content_version SET status='archived' WHERE id=p_version AND status='published';
  IF NOT FOUND THEN RAISE EXCEPTION 'Опубликованная версия не найдена' USING ERRCODE='23514'; END IF;
END $$;
CREATE FUNCTION hanyu.delete_draft_version(p_version uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.assert_editor();
  PERFORM 1 FROM hanyu.content_version WHERE id=p_version AND status='draft' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Удалить можно только черновик' USING ERRCODE='23514'; END IF;
  DELETE FROM hanyu.test_definition WHERE content_version_id=p_version;
  DELETE FROM hanyu.lesson WHERE content_version_id=p_version;
  DELETE FROM hanyu.task WHERE content_version_id=p_version;
  DELETE FROM hanyu.word WHERE content_version_id=p_version;
  DELETE FROM hanyu.character WHERE content_version_id=p_version;
  DELETE FROM hanyu.media_asset WHERE content_version_id=p_version;
  DELETE FROM hanyu.content_version WHERE id=p_version;
END $$;
CREATE FUNCTION hanyu.archive_user(p_user uuid,p_reason text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
BEGIN
  PERFORM hanyu.assert_editor();
  IF btrim(coalesce(p_reason,''))='' THEN RAISE EXCEPTION 'Нужна причина архивации' USING ERRCODE='22023'; END IF;
  PERFORM 1 FROM hanyu.app_user WHERE id=p_user AND status='active' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Активный пользователь не найден' USING ERRCODE='23514'; END IF;
  IF EXISTS (SELECT 1 FROM hanyu.learning_attempt WHERE user_id=p_user AND status='in_progress') THEN
    RAISE EXCEPTION 'У пользователя есть незавершённая попытка' USING ERRCODE='23514';
  END IF;
  INSERT INTO hanyu.user_archive(user_id,archived_by,reason) VALUES(p_user,hanyu.current_actor(),p_reason);
  UPDATE hanyu.app_user SET status='archived' WHERE id=p_user;
END $$;
