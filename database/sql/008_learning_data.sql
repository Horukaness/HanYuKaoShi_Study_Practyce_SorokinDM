DO $$ BEGIN IF EXISTS(SELECT 1 FROM hanyu.content_version WHERE id='755e6b96-f624-5e58-978f-46af8b739e76') THEN RAISE EXCEPTION 'Учебная версия уже загружена'; END IF; END $$;
INSERT INTO hanyu.app_user(id,email,password_hash,display_name,role_code) VALUES('12b301d9-9a81-5239-b2b1-8aedfbe807f6','admin@hanyukaoshi.local',current_setting('hanyu.seed_admin_hash'),'admin','content_admin');
INSERT INTO hanyu.app_user(id,email,password_hash,display_name,role_code) VALUES('236919bc-47f0-5df9-8d2b-34a1d7968844','learner@hanyukaoshi.local',current_setting('hanyu.seed_learner_hash'),'learner','learner');
INSERT INTO hanyu.app_user(id,email,password_hash,display_name,role_code) VALUES('2c07d56c-da4a-5188-9eac-f684aa51b687','other@hanyukaoshi.local',current_setting('hanyu.seed_learner_hash'),'other','learner');
INSERT INTO hanyu.content_version(id,code,created_by,description) VALUES
('755e6b96-f624-5e58-978f-46af8b739e76','hanyu-1','12b301d9-9a81-5239-b2b1-8aedfbe807f6','Учебные материалы китайского языка');
INSERT INTO hanyu.media_asset(id,content_version_id,relative_path,kind,mime_type,sha256,byte_size,source_url,license,attribution) VALUES
('2c34949e-0eea-5421-9ad6-0169818b1efb','755e6b96-f624-5e58-978f-46af8b739e76','audio/xiexie.ogg','audio','audio/ogg','92f681d7946c5082765ff93329125cad18fd8c42a910761907006895af99eca8',16824,'https://commons.wikimedia.org/wiki/File:Zh-xi%C3%A8xie.ogg','CC BY 2.0 FR','Wei Gao, Vion Nicolas'),
('7061cb55-0e5e-5d95-a04e-f5ce51d1ba98','755e6b96-f624-5e58-978f-46af8b739e76','audio/danshi.ogg','audio','audio/ogg','e35716f22008c546552b83649447d3bc57036081b3b252eb262885418a76f5e8',16068,'https://commons.wikimedia.org/wiki/File:Zh-d%C3%A0nsh%C3%AC.ogg','CC BY 2.0 FR','Wei Gao, Vion Nicolas'),
('9a51ddd3-af2c-5d55-8e09-ce4b1bab6ad1','755e6b96-f624-5e58-978f-46af8b739e76','characters/4e00.json','strokes','application/json','ed728673d86fb9aa559c5b150e59ffbee666b085d4a55597c524079a91ebc8ce',373,'https://github.com/chanind/hanzi-writer-data','Arphic Public License','chanind; skishore/makemeahanzi'),
('31a19b52-7c86-52e5-86c7-09db6b516437','755e6b96-f624-5e58-978f-46af8b739e76','characters/4e8c.json','strokes','application/json','24d4225b8514e5b169f44230ba38169f63e9d9875f31b478457841114dbe1faa',582,'https://github.com/chanind/hanzi-writer-data','Arphic Public License','chanind; skishore/makemeahanzi'),
('8b05c963-d98b-50b3-b6ae-734461429972','755e6b96-f624-5e58-978f-46af8b739e76','characters/4e09.json','strokes','application/json','917763e15ac14a5ece5067913da4156f3060f33ae0e172d3533275a494cec99c',732,'https://github.com/chanind/hanzi-writer-data','Arphic Public License','chanind; skishore/makemeahanzi'),
('551a141d-f914-5007-b41f-c2d66baf2c51','755e6b96-f624-5e58-978f-46af8b739e76','characters/4eba.json','strokes','application/json','18ffb9fb727576b0c3e7dc44914be7ffd43164de9ba121710824b83f27bd3bb1',659,'https://github.com/chanind/hanzi-writer-data','Arphic Public License','chanind; skishore/makemeahanzi'),
('59901949-64ce-56ac-ae11-ef24ccc72150','755e6b96-f624-5e58-978f-46af8b739e76','characters/5927.json','strokes','application/json','83c82950e903c915aa50d0d62b084a2d31c85fe68dce21e0acf39e2f9607e611',1034,'https://github.com/chanind/hanzi-writer-data','Arphic Public License','chanind; skishore/makemeahanzi'),
('8f0ab424-85af-5163-90ca-6c0a0007726d','755e6b96-f624-5e58-978f-46af8b739e76','characters/5c0f.json','strokes','application/json','72bf769c8c3426bffa578502eb8b1532fb1e622ddb6f40ded04e484290c0fe8c',830,'https://github.com/chanind/hanzi-writer-data','Arphic Public License','chanind; skishore/makemeahanzi');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('b2c38c1e-f766-50e0-8731-0cf87628ee91','word-xiexie','word');
INSERT INTO hanyu.word(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,audio_asset_id) VALUES
('2e4ed290-3589-5459-a938-04412556145e','755e6b96-f624-5e58-978f-46af8b739e76','b2c38c1e-f766-50e0-8731-0cf87628ee91',1,'谢谢','xièxie','спасибо','2c34949e-0eea-5421-9ad6-0169818b1efb');
INSERT INTO hanyu.word_category_link(word_id,category_code) VALUES
('2e4ed290-3589-5459-a938-04412556145e','verb');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('6a549a65-9b0f-5411-bfec-cdd881a67d65','word-danshi','word');
INSERT INTO hanyu.word(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,audio_asset_id) VALUES
('8213615a-d469-5e37-91c5-137706983415','755e6b96-f624-5e58-978f-46af8b739e76','6a549a65-9b0f-5411-bfec-cdd881a67d65',2,'但是','dànshì','но, однако','7061cb55-0e5e-5d95-a04e-f5ce51d1ba98');
INSERT INTO hanyu.word_category_link(word_id,category_code) VALUES
('8213615a-d469-5e37-91c5-137706983415','conjunction');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('9e7f7ec1-a3a2-5b6c-b099-314a11701312','word-zhongyu','word');
INSERT INTO hanyu.word(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,audio_asset_id) VALUES
('1344e29f-3380-5bf4-988b-ccb7beb021f8','755e6b96-f624-5e58-978f-46af8b739e76','9e7f7ec1-a3a2-5b6c-b099-314a11701312',3,'终于','zhōngyú','наконец',NULL);
INSERT INTO hanyu.word_category_link(word_id,category_code) VALUES
('1344e29f-3380-5bf4-988b-ccb7beb021f8','adverb');
INSERT INTO hanyu.word_example(id,word_id,position,hanzi,pinyin,translation) VALUES
('8707eb37-30fe-56c2-9f77-283917a0a3f2','2e4ed290-3589-5459-a938-04412556145e',0,'谢谢你！','Xièxie nǐ!','Спасибо тебе!'),
('1aac5495-c5ef-599e-bb00-af1ffa7fa4b1','2e4ed290-3589-5459-a938-04412556145e',1,'谢谢老师。','Xièxie lǎoshī.','Спасибо, учитель.');
INSERT INTO hanyu.word_example(id,word_id,position,hanzi,pinyin,translation) VALUES
('c5ca8b49-f8a3-588f-975b-f6ff3ce673b4','8213615a-d469-5e37-91c5-137706983415',0,'我想去，但是没有时间。','Wǒ xiǎng qù, dànshì méiyǒu shíjiān.','Я хочу пойти, но нет времени.'),
('30d5d617-3027-5097-82c5-49d9a06fdac7','8213615a-d469-5e37-91c5-137706983415',1,'他很忙，但是很高兴。','Tā hěn máng, dànshì hěn gāoxìng.','Он очень занят, но очень рад.');
INSERT INTO hanyu.word_example(id,word_id,position,hanzi,pinyin,translation) VALUES
('3eeca8b8-6b65-5d3c-8af4-3572a1595c86','1344e29f-3380-5bf4-988b-ccb7beb021f8',0,'我终于到了。','Wǒ zhōngyú dào le.','Я наконец добрался.'),
('cccb013e-288e-5a5a-94bd-aaa9f1c59066','1344e29f-3380-5bf4-988b-ccb7beb021f8',1,'他终于回家了。','Tā zhōngyú huí jiā le.','Он наконец вернулся домой.');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('6fb0759c-778c-5441-9659-99f097b387f0','character-4e00','character');
INSERT INTO hanyu.character(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,strokes_asset_id) VALUES
('2033eb88-d59d-502f-91a0-ae08748d1085','755e6b96-f624-5e58-978f-46af8b739e76','6fb0759c-778c-5441-9659-99f097b387f0',1,'一','yī','один','9a51ddd3-af2c-5d55-8e09-ce4b1bab6ad1');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('74aa7d6a-0fe3-5518-844b-8298943e0329','character-4e8c','character');
INSERT INTO hanyu.character(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,strokes_asset_id) VALUES
('bc5c0fd4-5ff2-5916-8596-ab711a9e0d18','755e6b96-f624-5e58-978f-46af8b739e76','74aa7d6a-0fe3-5518-844b-8298943e0329',1,'二','èr','два','31a19b52-7c86-52e5-86c7-09db6b516437');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('2bfd76bf-76aa-501f-92f9-9f0ae3601a13','character-4e09','character');
INSERT INTO hanyu.character(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,strokes_asset_id) VALUES
('b19aec70-d9d0-5a72-89bc-eb364c0b3d9e','755e6b96-f624-5e58-978f-46af8b739e76','2bfd76bf-76aa-501f-92f9-9f0ae3601a13',1,'三','sān','три','8b05c963-d98b-50b3-b6ae-734461429972');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('facf1147-d4ad-5e66-8fb7-d705f583b91c','character-4eba','character');
INSERT INTO hanyu.character(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,strokes_asset_id) VALUES
('a5d1523a-f4cf-597f-bf6b-e4422844771e','755e6b96-f624-5e58-978f-46af8b739e76','facf1147-d4ad-5e66-8fb7-d705f583b91c',1,'人','rén','человек','551a141d-f914-5007-b41f-c2d66baf2c51');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('dd7edee9-6981-500e-8639-eaf3a3deca72','character-5927','character');
INSERT INTO hanyu.character(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,strokes_asset_id) VALUES
('0265e67d-5262-58bf-b39e-4ca58136c8fc','755e6b96-f624-5e58-978f-46af8b739e76','dd7edee9-6981-500e-8639-eaf3a3deca72',1,'大','dà','большой','59901949-64ce-56ac-ae11-ef24ccc72150');
INSERT INTO hanyu.study_item(id,stable_key,kind) VALUES
('32ebfd3b-9bed-54ef-8d71-966fdfe11234','character-5c0f','character');
INSERT INTO hanyu.character(id,content_version_id,item_id,hsk_level_id,hanzi,pinyin,translation,strokes_asset_id) VALUES
('6e5f3867-e4f5-5536-a5ae-1cbef94d9d6a','755e6b96-f624-5e58-978f-46af8b739e76','32ebfd3b-9bed-54ef-8d71-966fdfe11234',1,'小','xiǎo','маленький','8f0ab424-85af-5163-90ca-6c0a0007726d');
INSERT INTO hanyu.lesson(id,content_version_id,stable_key,hsk_level_id,title,theory,position) VALUES
('55da114b-3ce2-5760-bace-729dff86f288','755e6b96-f624-5e58-978f-46af8b739e76','politeness',1,'Благодарность','谢谢 употребляется для выражения благодарности.',0),
('accc78da-6251-5337-a3cf-26757d3afdc0','755e6b96-f624-5e58-978f-46af8b739e76','contrast',2,'Противопоставление','但是 соединяет части предложения с противопоставлением.',0);
INSERT INTO hanyu.lesson_word(lesson_id,word_id,position) VALUES
('55da114b-3ce2-5760-bace-729dff86f288','2e4ed290-3589-5459-a938-04412556145e',0),
('accc78da-6251-5337-a3cf-26757d3afdc0','8213615a-d469-5e37-91c5-137706983415',0);
INSERT INTO hanyu.task(id,content_version_id,stable_key,hsk_level_id,type_code,skill,prompt,explanation,media_asset_id) VALUES
('314083df-03cb-50bc-b902-4980cc31e1f6','755e6b96-f624-5e58-978f-46af8b739e76','task0',1,'audio_choice','listening','Прослушайте слово и выберите перевод.','Запись содержит слово 谢谢.','2c34949e-0eea-5421-9ad6-0169818b1efb');
INSERT INTO hanyu.lesson_task(lesson_id,task_id,position) VALUES
('55da114b-3ce2-5760-bace-729dff86f288','314083df-03cb-50bc-b902-4980cc31e1f6',0);
INSERT INTO hanyu.task_option(id,task_id,position,text_value,is_correct) VALUES
('916cafe1-4149-5472-be00-d9e92089fea2','314083df-03cb-50bc-b902-4980cc31e1f6',0,'Спасибо',true),
('ad42d177-bed7-5629-b94c-e8c972d289bd','314083df-03cb-50bc-b902-4980cc31e1f6',1,'До свидания',false);
INSERT INTO hanyu.task(id,content_version_id,stable_key,hsk_level_id,type_code,skill,prompt,explanation,media_asset_id) VALUES
('574f99ae-6773-52d0-9ee2-06ea1f26a157','755e6b96-f624-5e58-978f-46af8b739e76','task1',1,'question_answer','reading','Как ответить на благодарность?','На благодарность отвечают 不客气.',NULL);
INSERT INTO hanyu.lesson_task(lesson_id,task_id,position) VALUES
('55da114b-3ce2-5760-bace-729dff86f288','574f99ae-6773-52d0-9ee2-06ea1f26a157',1);
INSERT INTO hanyu.task_option(id,task_id,position,text_value,is_correct) VALUES
('a56c96e7-30e8-5509-9112-258760586bf6','574f99ae-6773-52d0-9ee2-06ea1f26a157',0,'不客气',true),
('ac493e59-feba-5207-a733-569f3c9a6c83','574f99ae-6773-52d0-9ee2-06ea1f26a157',1,'你好',false);
INSERT INTO hanyu.task(id,content_version_id,stable_key,hsk_level_id,type_code,skill,prompt,explanation,media_asset_id) VALUES
('d3973d6d-ea97-5b9d-8b29-efc6a6ae9a8e','755e6b96-f624-5e58-978f-46af8b739e76','task2',2,'fill_blank','grammar','我想去，___没有时间。','但是 обозначает противопоставление.',NULL);
INSERT INTO hanyu.lesson_task(lesson_id,task_id,position) VALUES
('accc78da-6251-5337-a3cf-26757d3afdc0','d3973d6d-ea97-5b9d-8b29-efc6a6ae9a8e',2);
INSERT INTO hanyu.task_option(id,task_id,position,text_value,is_correct) VALUES
('cf4f26ea-1ebd-5095-9162-fbc0d42dd11d','d3973d6d-ea97-5b9d-8b29-efc6a6ae9a8e',0,'但是',true),
('3ac73f5b-d373-5698-b1af-3a3493adc37e','d3973d6d-ea97-5b9d-8b29-efc6a6ae9a8e',1,'谢谢',false);
INSERT INTO hanyu.task(id,content_version_id,stable_key,hsk_level_id,type_code,skill,prompt,explanation,media_asset_id) VALUES
('26441fe2-0745-55be-9a79-2e09784546ec','755e6b96-f624-5e58-978f-46af8b739e76','task3',2,'sentence_order','grammar','Составьте предложение: 我 / 很 / 忙。','我很忙 означает «Я очень занят».',NULL);
INSERT INTO hanyu.lesson_task(lesson_id,task_id,position) VALUES
('accc78da-6251-5337-a3cf-26757d3afdc0','26441fe2-0745-55be-9a79-2e09784546ec',3);
INSERT INTO hanyu.task_token(id,task_id,correct_position,text_value) VALUES
('93f3811a-6874-5bc1-bb29-f9cbffff4489','26441fe2-0745-55be-9a79-2e09784546ec',0,'我'),
('8e058a6a-ba9b-5cdf-9615-e45373652ab9','26441fe2-0745-55be-9a79-2e09784546ec',1,'很'),
('65600491-5dc5-551d-b33e-db270236fb81','26441fe2-0745-55be-9a79-2e09784546ec',2,'忙');
INSERT INTO hanyu.task(id,content_version_id,stable_key,hsk_level_id,type_code,skill,prompt,explanation,media_asset_id) VALUES
('8c4ef05c-2800-5907-944e-5f646613a800','755e6b96-f624-5e58-978f-46af8b739e76','task4',1,'pinyin_writing','writing','Введите иероглифы: xièxie.','xièxie записывается как 谢谢.',NULL);
INSERT INTO hanyu.lesson_task(lesson_id,task_id,position) VALUES
('55da114b-3ce2-5760-bace-729dff86f288','8c4ef05c-2800-5907-944e-5f646613a800',4);
INSERT INTO hanyu.task_accepted_answer(task_id,text_value) VALUES
('8c4ef05c-2800-5907-944e-5f646613a800','谢谢');
