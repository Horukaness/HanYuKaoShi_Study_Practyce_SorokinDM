ALTER TABLE hanyu.content_version ADD COLUMN frozen_payload jsonb;
DO $$
BEGIN
  IF EXISTS(SELECT 1 FROM hanyu.content_version v WHERE status<>'draft' AND
    encode(sha256(convert_to(hanyu.content_payload(v.id)::text,'UTF8')),'hex')<>manifest_sha256) THEN
    RAISE EXCEPTION 'Сначала восстановите согласованность опубликованных пакетов' USING ERRCODE='23514';
  END IF;
END $$;
DROP TRIGGER guard_version ON hanyu.content_version;
UPDATE hanyu.content_version SET frozen_payload=hanyu.content_payload(id) WHERE status<>'draft';
CREATE TRIGGER guard_version BEFORE INSERT OR UPDATE OR DELETE ON hanyu.content_version
FOR EACH ROW EXECUTE FUNCTION hanyu.guard_version();
ALTER TABLE hanyu.content_version ADD CONSTRAINT content_version_frozen_payload_check
CHECK((status='draft' AND frozen_payload IS NULL) OR
  (status<>'draft' AND frozen_payload IS NOT NULL AND
   manifest_sha256=encode(sha256(convert_to(frozen_payload::text,'UTF8')),'hex')));
ALTER FUNCTION hanyu.content_payload(uuid) RENAME TO content_payload_live;
CREATE FUNCTION hanyu.content_payload(p_version uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=hanyu,pg_temp AS $$
  SELECT coalesce(v.frozen_payload,hanyu.content_payload_live(p_version))
  FROM hanyu.content_version v WHERE v.id=p_version
$$;
ALTER FUNCTION hanyu.content_payload(uuid) OWNER TO hanyu_owner;
REVOKE ALL ON FUNCTION hanyu.content_payload(uuid) FROM PUBLIC;
CREATE OR REPLACE FUNCTION hanyu.guard_content_write() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE v_old uuid; v_new uuid; r jsonb; other_version uuid; kind_value text;
BEGIN
  IF TG_OP<>'INSERT' THEN
    v_old:=hanyu.content_record_version(TG_TABLE_NAME,to_jsonb(OLD));
    IF v_old IS NOT NULL THEN
      UPDATE hanyu.content_version SET description=description WHERE id=v_old AND status='draft';
      IF NOT FOUND THEN
        RAISE EXCEPTION 'Опубликованный материал изменять нельзя' USING ERRCODE='23514';
      END IF;
    END IF;
  END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; END IF;
  r:=to_jsonb(NEW);
  v_new:=hanyu.content_record_version(TG_TABLE_NAME,r);
  IF TG_OP='UPDATE' AND v_old IS DISTINCT FROM v_new THEN
    RAISE EXCEPTION 'Материал нельзя переносить между версиями; создайте новую запись' USING ERRCODE='23514';
  END IF;
  IF v_old IS NULL THEN
    UPDATE hanyu.content_version SET description=description WHERE id=v_new AND status='draft';
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Материал должен относиться к черновику версии' USING ERRCODE='23514';
    END IF;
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
CREATE OR REPLACE FUNCTION hanyu.publish_content_version(p_version uuid) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=hanyu,pg_temp AS $$
DECLARE v hanyu.content_version; t record; correct_options integer; option_count integer; hash_value text; payload jsonb;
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
    IF t.skill='listening' AND NOT EXISTS (SELECT 1 FROM hanyu.media_asset WHERE id=t.media_asset_id AND kind='audio') AND NOT EXISTS(SELECT 1 FROM hanyu.task_media tm JOIN hanyu.media_asset m ON m.id=tm.media_asset_id WHERE tm.task_id=t.id AND m.kind='audio') THEN
      RAISE EXCEPTION 'У задания аудирования нет аудиофайла' USING ERRCODE='23514';
    END IF;
  END LOOP;
  FOR t IN SELECT id FROM hanyu.test_definition WHERE content_version_id=p_version AND is_active LOOP
    PERFORM hanyu.validate_test(t.id);
  END LOOP;
  payload:=hanyu.content_payload_live(p_version);
  hash_value:=encode(sha256(convert_to(payload::text,'UTF8')),'hex');
  UPDATE hanyu.content_version SET status='published',published_at=clock_timestamp(),manifest_sha256=hash_value,frozen_payload=payload WHERE id=p_version;
  RETURN hash_value;
END $$;


ALTER FUNCTION hanyu.validate_test(uuid) RENAME TO validate_test_sections;
CREATE FUNCTION hanyu.validate_test(p_test uuid) RETURNS void
LANGUAGE plpgsql STABLE SET search_path=hanyu,pg_temp AS $$
DECLARE definition hanyu.test_definition; section record; counts integer[]; part record;
BEGIN
  PERFORM hanyu.validate_test_sections(p_test);
  SELECT * INTO STRICT definition FROM hanyu.test_definition WHERE id=p_test;
  IF definition.kind<>'mock' THEN RETURN; END IF;
  IF definition.hsk_level_id NOT IN (1,2,3) THEN
    RAISE EXCEPTION 'Для уровня ещё не определена структура HSK 2.0' USING ERRCODE='23514';
  END IF;
  FOR section IN SELECT * FROM hanyu.test_section WHERE test_id=p_test LOOP
    counts:=CASE
      WHEN definition.hsk_level_id=1 THEN ARRAY[5,5,5,5]
      WHEN definition.hsk_level_id=2 AND section.code='listening' THEN ARRAY[10,10,10,5]
      WHEN definition.hsk_level_id=2 THEN ARRAY[5,5,5,10]
      WHEN section.code='listening' THEN ARRAY[10,10,10,10]
      WHEN section.code='reading' THEN ARRAY[10,10,10]
      ELSE ARRAY[5,5] END;
    IF EXISTS(SELECT 1 FROM hanyu.test_task WHERE section_id=section.id
      AND part_number NOT BETWEEN 1 AND cardinality(counts)) THEN
      RAISE EXCEPTION 'Недопустимый номер части экзамена' USING ERRCODE='23514';
    END IF;
    FOR part IN SELECT n,counts[n] AS expected FROM generate_subscripts(counts,1) n LOOP
      IF (SELECT count(*) FROM hanyu.test_task WHERE section_id=section.id AND part_number=part.n)<>part.expected THEN
        RAISE EXCEPTION 'Раздел %, часть %: требуется % заданий',section.code,part.n,part.expected USING ERRCODE='23514';
      END IF;
    END LOOP;
    IF EXISTS(SELECT 1 FROM hanyu.test_task tt JOIN hanyu.task t ON t.id=tt.task_id
      JOIN hanyu.task_type ty ON ty.code=t.type_code WHERE tt.section_id=section.id AND
      ((section.code IN ('listening','reading') AND ty.answer_kind<>'choice') OR
       (section.code='writing' AND ((tt.part_number=1 AND t.type_code<>'sentence_order') OR
         (tt.part_number=2 AND t.type_code<>'pinyin_writing'))))) THEN
      RAISE EXCEPTION 'Формат ответа не соответствует части экзамена' USING ERRCODE='23514';
    END IF;
    IF EXISTS(SELECT 1 FROM hanyu.test_task tt JOIN hanyu.task t ON t.id=tt.task_id
      WHERE tt.section_id=section.id AND
      ((section.code='listening' AND t.type_code<>'audio_choice') OR
       (section.code='reading' AND
        t.type_code<>CASE
          WHEN definition.hsk_level_id=1 AND tt.part_number IN (1,2) THEN 'image_match'
          WHEN definition.hsk_level_id=1 AND tt.part_number=4 THEN 'fill_blank'
          WHEN definition.hsk_level_id=2 AND tt.part_number=1 THEN 'image_match'
          WHEN definition.hsk_level_id IN (2,3) AND tt.part_number=2 THEN 'fill_blank'
          ELSE 'question_answer' END))) THEN
      RAISE EXCEPTION 'Тип задания не соответствует части HSK 2.0' USING ERRCODE='23514';
    END IF;
    IF EXISTS(SELECT 1 FROM hanyu.test_task tt JOIN hanyu.task t ON t.id=tt.task_id
      WHERE tt.section_id=section.id AND
      ((section.code='reading' AND ((definition.hsk_level_id=1 AND tt.part_number IN (1,2)) OR
          (definition.hsk_level_id=2 AND tt.part_number=1))) OR
       (section.code='listening' AND ((definition.hsk_level_id=1 AND tt.part_number<=3) OR
          (definition.hsk_level_id=2 AND tt.part_number<=2) OR
          (definition.hsk_level_id=3 AND tt.part_number=1))))
      AND NOT EXISTS(SELECT 1 FROM hanyu.media_asset m WHERE m.kind='image' AND
        (m.id=t.media_asset_id OR EXISTS(SELECT 1 FROM hanyu.task_media tm WHERE tm.task_id=t.id AND tm.media_asset_id=m.id)
          OR EXISTS(SELECT 1 FROM hanyu.task_option opt WHERE opt.task_id=t.id AND opt.media_asset_id=m.id)))) THEN
      RAISE EXCEPTION 'В части с изображениями отсутствует изображение' USING ERRCODE='23514';
    END IF;
  END LOOP;
END $$;
ALTER FUNCTION hanyu.validate_test(uuid) OWNER TO hanyu_owner;
REVOKE ALL ON FUNCTION hanyu.validate_test(uuid) FROM PUBLIC;
