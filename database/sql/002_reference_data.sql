INSERT INTO hanyu.app_role(code,title) VALUES
('learner','Обучающийся'),('content_admin','Администратор контента');
INSERT INTO hanyu.hsk_level VALUES
(1,150,20,20,0,2400,2100),
(2,300,35,25,0,3300,3000),
(3,600,40,30,10,5400,5100);
INSERT INTO hanyu.word_category VALUES
('verb','Глаголы'),('verb_verb','Глагольно-глагольные конструкции'),
('verb_object','Глагольно-объектные конструкции'),('noun','Существительные'),
('adjective','Прилагательные'),('adverb','Наречия'),('pronoun','Местоимения'),
('numeral','Числительные'),('measure_word','Счётные слова'),('preposition','Предлоги'),
('conjunction','Союзы'),('particle','Частицы'),('other','Другие слова');
INSERT INTO hanyu.task_type VALUES
('audio_choice','Выбор ответа по аудиозаписи','choice'),
('image_match','Сопоставление изображения и текста','choice'),
('question_answer','Сопоставление вопроса и ответа','choice'),
('fill_blank','Заполнение пропуска','choice'),
('sentence_order','Составление предложения','sentence'),
('pinyin_writing','Ввод иероглифов по пиньиню','text');
