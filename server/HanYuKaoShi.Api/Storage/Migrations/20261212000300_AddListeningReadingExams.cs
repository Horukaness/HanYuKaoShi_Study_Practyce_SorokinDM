using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Api.Storage.Migrations;

[DbContext(typeof(ApiDbContext))]
[Migration("20261212000300_AddListeningReadingExams")]
public sealed class AddListeningReadingExams : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("""
        ALTER TABLE hanyu.test_definition ADD COLUMN scope text NOT NULL DEFAULT 'full';
        ALTER TABLE hanyu.test_definition ADD CONSTRAINT test_scope CHECK(scope='full' OR (scope='listening_reading' AND kind='mock' AND hsk_level_id IN (3,4)));
        CREATE OR REPLACE FUNCTION hanyu.validate_test(p_test uuid)
         RETURNS void
         LANGUAGE plpgsql
         STABLE
         SET search_path TO 'hanyu', 'pg_temp'
        AS $function$
        DECLARE definition hanyu.test_definition; section record; counts integer[]; part record;
        BEGIN
          SELECT * INTO STRICT definition FROM hanyu.test_definition WHERE id=p_test;
          IF definition.scope='listening_reading' THEN
            IF definition.kind<>'mock' OR definition.hsk_level_id NOT IN (3,4) OR
              definition.duration_seconds<>(CASE definition.hsk_level_id WHEN 3 THEN 4200 ELSE 4500 END) THEN
              RAISE EXCEPTION 'Неверная структура тренировки аудирования и чтения' USING ERRCODE='23514';
            END IF;
            IF (SELECT count(*) FROM hanyu.test_section WHERE test_id=p_test)<>2 OR
              EXISTS(SELECT 1 FROM hanyu.test_section WHERE test_id=p_test AND
                (code NOT IN ('listening','reading') OR max_score<>100)) THEN
              RAISE EXCEPTION 'Для тренировки нужны только аудирование и чтение' USING ERRCODE='23514';
            END IF;
            FOR section IN SELECT * FROM hanyu.test_section WHERE test_id=p_test LOOP
              counts:=CASE
                WHEN definition.hsk_level_id=3 AND section.code='listening' THEN ARRAY[10,10,10,10]
                WHEN definition.hsk_level_id=3 THEN ARRAY[10,10,10]
                WHEN section.code='listening' THEN ARRAY[10,15,20]
                ELSE ARRAY[10,10,20] END;
              IF EXISTS(SELECT 1 FROM hanyu.test_task WHERE section_id=section.id AND part_number NOT BETWEEN 1 AND cardinality(counts)) THEN
                RAISE EXCEPTION 'Неверный номер части тренировки' USING ERRCODE='23514';
              END IF;
              FOR part IN SELECT n,counts[n] AS expected FROM generate_subscripts(counts,1) n LOOP
                IF (SELECT count(*) FROM hanyu.test_task WHERE section_id=section.id AND part_number=part.n)<>part.expected THEN
                  RAISE EXCEPTION 'Неполная часть тренировки' USING ERRCODE='23514';
                END IF;
              END LOOP;
              IF EXISTS(SELECT 1 FROM hanyu.test_task tt JOIN hanyu.task t ON t.id=tt.task_id
                JOIN hanyu.task_type ty ON ty.code=t.type_code WHERE tt.section_id=section.id AND
                (t.content_version_id<>definition.content_version_id OR t.hsk_level_id<>definition.hsk_level_id OR
                 t.skill<>section.code OR ty.answer_kind<>'choice' OR
                 (section.code='listening' AND NOT EXISTS(SELECT 1 FROM hanyu.media_asset m WHERE m.id=t.media_asset_id AND m.kind='audio')))) THEN
                RAISE EXCEPTION 'Неверное задание тренировки' USING ERRCODE='23514';
              END IF;
            END LOOP;
            RETURN;
          END IF;
          PERFORM hanyu.validate_test_sections(p_test);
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
        END $function$
        """);

    protected override void Down(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("""
        CREATE OR REPLACE FUNCTION hanyu.validate_test(p_test uuid)
         RETURNS void
         LANGUAGE plpgsql
         STABLE
         SET search_path TO 'hanyu', 'pg_temp'
        AS $function$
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
        END $function$
        ALTER TABLE hanyu.test_definition DROP COLUMN scope;
        """);
}
