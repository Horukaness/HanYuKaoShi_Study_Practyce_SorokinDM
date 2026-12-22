ALTER TABLE hanyu.hsk_level
    DROP CONSTRAINT hsk_level_id_check,
    ADD CONSTRAINT hsk_level_id_check CHECK (id > 0);

ALTER TABLE hanyu.task_option
    DROP CONSTRAINT task_option_text_value_check,
    ADD CONSTRAINT task_option_text_value_check
        CHECK (btrim(text_value) <> '' OR media_asset_id IS NOT NULL);
