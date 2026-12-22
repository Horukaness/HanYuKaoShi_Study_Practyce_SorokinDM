import 'dart:convert';

import '../characters/study_character.dart';
import '../dictionary/word.dart';
import '../exams/exam_paper.dart';
import '../diagnostics/diagnostic_question.dart';
import 'content_version.dart';

typedef ContentRow = Map<String, dynamic>;

List<ContentRow> contentRows(ContentRow json, String key) =>
    (json[key] as List? ?? []).map((item) => item as ContentRow).toList();

String localContentId(String kind, String stableKey, String remoteId) {
  if (kind == 'word') {
    if (RegExp(r'^(hsk20-[a-f0-9]{16}|hsk2-word-[0-9]{4})$')
        .hasMatch(stableKey)) {
      return stableKey;
    }
    return const {
          'word-xiexie': 'hsk2-word-0001',
          'word-danshi': 'hsk2-word-0002',
          'word-zhongyu': 'hsk2-word-0003',
        }[stableKey] ??
        remoteId;
  }
  if (kind == 'lesson') {
    return const {
          'politeness': 'hsk2-lesson-0001',
          'contrast': 'hsk2-lesson-0002',
        }[stableKey] ??
        remoteId;
  }
  if (kind == 'character' && stableKey.startsWith('character-')) {
    final id = stableKey.substring(10);
    final value = int.tryParse(id, radix: 16);
    if (RegExp(r'^[a-f0-9]{4,6}$').hasMatch(id) &&
        value != null &&
        value >= 0x4e00 &&
        value <= 0x9fff) {
      return id;
    }
  }
  return remoteId;
}

class CatalogOption {
  CatalogOption(this.id, this.text, this.image, this.correct);
  final String id;
  final String text;
  final String? image;
  final bool correct;
}

class CatalogTask {
  CatalogTask({
    required this.id,
    required this.level,
    required this.kind,
    required this.type,
    required this.prompt,
    required this.explanation,
    required this.options,
    required this.tokens,
    required this.acceptedAnswers,
    this.audio,
    this.image,
  });
  final String id;
  final int level;
  final String kind;
  final String type;
  final String prompt;
  final String explanation;
  final List<CatalogOption> options;
  final List<String> tokens;
  final List<String> acceptedAnswers;
  final String? audio;
  final String? image;
  Iterable<String> get media => [
    ?audio,
    ?image,
    ...options.map((option) => option.image).whereType<String>(),
  ];
  String get correctAnswer => kind == 'choice'
      ? options.firstWhere((option) => option.correct).text
      : kind == 'sentence'
      ? tokens.join()
      : acceptedAnswers.first;
}

class CatalogLesson {
  CatalogLesson({
    required this.id,
    required this.remoteId,
    required this.level,
    required this.title,
    required this.theory,
    required this.wordIds,
    required this.tasks,
    this.stableKey = '',
  });
  final String id;
  final String remoteId;
  final int level;
  final String title;
  final String theory;
  final List<String> wordIds;
  final List<CatalogTask> tasks;
  final String stableKey;
  bool get isReview => stableKey.startsWith('review-');
  bool get isDialogue => stableKey.startsWith('dialogue-');
  bool get isThematic => stableKey.startsWith('thematic-');
}

class InstalledCatalog {
  InstalledCatalog({required this.download, required this.payload}) {
    final json = jsonDecode(payload) as ContentRow;
    final version = download.manifest.version;
    if ((json['contentVersion'] as Map)['id'] != version.id ||
        json['schemaVersion'] != version.schemaVersion) {
      throw const FormatException('Версия материалов не соответствует пакету');
    }
    for (final collection in [
      'words',
      'characters',
      'lessons',
      'tasks',
      'tests',
      'media',
    ]) {
      if (contentRows(
        json,
        collection,
      ).any((row) => row['content_version_id'] != version.id)) {
        throw const FormatException(
          'Материалы относятся к другой версии пакета',
        );
      }
    }
    final files = {for (final file in download.manifest.files) file.id: file};
    final media = <String, String>{};
    final mediaKinds = <String, String>{};
    for (final row in contentRows(json, 'media')) {
      final file = files[row['id']];
      if (file == null ||
          file.bytes != row['byte_size'] ||
          file.sha256 != row['sha256']) {
        throw const FormatException('Неверные ссылки на учебные файлы');
      }
      media[file.id] = download.file(file).uri.toString();
      mediaKinds[file.id] = row['kind'] as String;
    }
    String? mediaPath(Object? id) {
      if (id == null) return null;
      final path = media[id];
      if (path == null) throw const FormatException('Отсутствует учебный файл');
      return path;
    }

    final stable = {
      for (final row in contentRows(json, 'studyItems'))
        row['id']: row['stable_key'] as String,
    };
    final localWords = <String, String>{};
    words = contentRows(json, 'words').map((row) {
      final remoteId = row['id'] as String;
      final localId = localContentId(
        'word',
        stable[row['item_id']] ?? '',
        remoteId,
      );
      localWords[remoteId] = localId;
      final examples =
          contentRows(
            json,
            'wordExamples',
          ).where((example) => example['word_id'] == remoteId).toList()..sort(
            (a, b) => (a['position'] as int).compareTo(b['position'] as int),
          );
      final categories = contentRows(json, 'wordCategoryLinks')
          .where((link) => link['word_id'] == remoteId)
          .map((link) {
            final code = link['category_code'] as String;
            return switch (code) {
              'verb_verb' => WordCategory.verbVerb,
              'verb_object' => WordCategory.verbObject,
              'measure_word' => WordCategory.measureWord,
              _ => WordCategory.values.firstWhere(
                (category) => category.name == code,
                orElse: () => WordCategory.other,
              ),
            };
          })
          .toSet();
      final level = row['hsk_level_id'] as int;
      if (!dictionaryLevels.contains(level)) {
        throw const FormatException(
          'Уровень пакета не поддерживается приложением',
        );
      }
      return Word(
        id: localId,
        hanzi: row['hanzi'] as String,
        pinyin: row['pinyin'] as String,
        translation: row['translation'] as String,
        hskLevel: level,
        categories: categories,
        audioPath: mediaPath(row['audio_asset_id']),
        isSupplemental: row['is_supplemental'] as bool? ?? false,
        examples: examples
            .map(
              (example) => ExampleSentence(
                hanzi: example['hanzi'] as String,
                pinyin: example['pinyin'] as String,
                translation: example['translation'] as String,
                attribution: example['attribution'] as String? ?? '',
              ),
            )
            .toList(),
      );
    }).toList();
    characters = contentRows(json, 'characters')
        .where((row) => row['strokes_asset_id'] != null)
        .map((row) {
          final localId = localContentId(
            'character',
            stable[row['item_id']] ?? '',
            row['id'] as String,
          );
          final linkedWords = contentRows(json, 'wordCharacters')
              .where((link) => link['character_id'] == row['id'])
              .map((link) => localWords[link['word_id']])
              .whereType<String>()
              .toSet();
          final examples = <ExampleSentence>[];
          final seen = <String>{};
          for (final word in words.where(
            (word) => linkedWords.contains(word.id),
          )) {
            for (final example in word.examples) {
              if (example.hanzi.contains(row['hanzi'] as String) &&
                  seen.add(example.hanzi)) {
                examples.add(example);
              }
              if (examples.length == 2) break;
            }
            if (examples.length == 2) break;
          }
          return StudyCharacter(
            id: localId,
            hanzi: row['hanzi'] as String,
            pinyin: row['pinyin'] as String,
            translation: row['translation'] as String,
            strokesPath: mediaPath(row['strokes_asset_id']),
            audioPath: mediaPath(row['audio_asset_id']),
            hskLevel: row['hsk_level_id'] as int,
            examples: examples,
          );
        })
        .toList();
    final kinds = {
      for (final row in contentRows(json, 'taskTypes'))
        row['code']: row['answer_kind'],
    };
    tasks = {};
    for (final row in contentRows(json, 'tasks')) {
      final id = row['id'] as String;
      final options =
          contentRows(
            json,
            'options',
          ).where((option) => option['task_id'] == id).toList()..sort(
            (a, b) => (a['position'] as int).compareTo(b['position'] as int),
          );
      final tokens =
          contentRows(
            json,
            'tokens',
          ).where((token) => token['task_id'] == id).toList()..sort(
            (a, b) => (a['correct_position'] as int).compareTo(
              b['correct_position'] as int,
            ),
          );
      final kind = kinds[row['type_code']] as String;
      final linkedMedia = contentRows(json, 'taskMedia')
          .where((link) => link['task_id'] == id)
          .map((link) => link['media_asset_id'])
          .toList();
      if (row['media_asset_id'] != null) {
        linkedMedia.insert(0, row['media_asset_id']);
      }
      final optionMedia = options.map((o) => o['media_asset_id']).toSet();
      String? firstMedia(String kind) {
        final ids = linkedMedia.where(
          (id) => mediaKinds[id] == kind &&
              (kind != 'image' || !optionMedia.contains(id)),
        );
        return ids.isEmpty ? null : mediaPath(ids.first);
      }

      final accepted = contentRows(json, 'acceptedAnswers')
          .where((answer) => answer['task_id'] == id)
          .map((answer) => answer['text_value'] as String)
          .toList();
      if ((kind == 'choice' &&
              (options.length < 2 ||
                  options
                          .where((option) => option['is_correct'] == true)
                          .length !=
                      1)) ||
          (kind == 'sentence' && tokens.length < 2) ||
          (kind == 'text' && accepted.isEmpty)) {
        throw const FormatException('Не заполнены ответы учебного задания');
      }
      tasks[id] = CatalogTask(
        id: id,
        level: row['hsk_level_id'] as int,
        kind: kind,
        type: row['type_code'] as String,
        prompt: row['prompt'] as String,
        explanation: row['explanation'] as String,
        options: options
            .map(
              (option) => CatalogOption(
                option['id'] as String,
                option['text_value'] as String,
                mediaPath(option['media_asset_id']),
                option['is_correct'] as bool,
              ),
            )
            .toList(),
        tokens: tokens.map((token) => token['text_value'] as String).toList(),
        acceptedAnswers: accepted,
        audio: firstMedia('audio'),
        image: firstMedia('image'),
      );
    }
    const lessonIds = {
      'politeness': 'hsk2-lesson-0001',
      'contrast': 'hsk2-lesson-0002',
    };
    final lessonRows = contentRows(json, 'lessons')
      ..sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
    lessons = lessonRows.map((row) {
      final id = row['id'] as String;
      final links =
          contentRows(
            json,
            'lessonTasks',
          ).where((link) => link['lesson_id'] == id).toList()..sort(
            (a, b) => (a['position'] as int).compareTo(b['position'] as int),
          );
      return CatalogLesson(
        id: lessonIds[row['stable_key']] ?? id,
        remoteId: id,
        stableKey: row['stable_key'] as String? ?? '',
        level: row['hsk_level_id'] as int,
        title: row['title'] as String,
        theory: row['theory'] as String,
        wordIds: contentRows(json, 'lessonWords')
            .where((link) => link['lesson_id'] == id)
            .map((link) => localWords[link['word_id']]!)
            .toList(),
        tasks: links.map((link) => tasks[link['task_id']]!).toList(),
      );
    }).toList();
    papers = [];
    diagnostics = [];
    for (final test in contentRows(json, 'tests')) {
      final sections =
          contentRows(
            json,
            'sections',
          ).where((section) => section['test_id'] == test['id']).toList()..sort(
            (a, b) => (a['position'] as int).compareTo(b['position'] as int),
          );
      final questions = <ExamQuestion>[];
      for (final section in sections) {
        final links =
            contentRows(
                json,
                'testTasks',
              ).where((link) => link['section_id'] == section['id']).toList()
              ..sort(
                (a, b) =>
                    (a['position'] as int).compareTo(b['position'] as int),
              );
        for (final link in links) {
          final task = tasks[link['task_id']]!;
          if (test['kind'] == 'diagnostic') {
            if (task.kind == 'choice') {
              diagnostics.add(
                DiagnosticQuestion(
                  id: task.id,
                  level: task.level,
                  skill: task.audio != null
                      ? DiagnosticSkill.listening
                      : task.type == 'fill_blank'
                      ? DiagnosticSkill.grammar
                      : DiagnosticSkill.vocabulary,
                  prompt: task.prompt,
                  options: task.options.map((option) => option.text).toList(),
                  correctIndex: task.options.indexWhere(
                    (option) => option.correct,
                  ),
                  explanation: task.explanation,
                  audioAsset: task.audio,
                ),
              );
            }
          } else if (section['code'] == 'writing' &&
              (task.kind == 'sentence' || task.kind == 'text')) {
            questions.add(
              ExamQuestion(
                id: task.id,
                section: ExamSection.writing,
                part: link['part_number'] as int,
                instruction: task.kind == 'sentence'
                    ? 'Введите предложение из данных слов.'
                    : 'Введите пропущенный иероглиф по пиньиню.',
                prompt: task.prompt,
                options: [
                  ExamOption(text: task.correctAnswer),
                  const ExamOption(text: 'Другой ответ'),
                ],
                correctIndex: 0,
                explanation: task.explanation,
              ),
            );
          } else if (task.kind == 'choice') {
            questions.add(
              ExamQuestion(
                id: task.id,
                section: ExamSection.values.byName(section['code'] as String),
                part: link['part_number'] as int? ?? 1,
                instruction: section['code'] == 'reading'
                    ? 'Выберите ответ.'
                    : task.prompt,
                prompt: section['code'] == 'reading' ? task.prompt : '',
                options: task.options
                    .map(
                      (option) =>
                          ExamOption(text: option.text, image: option.image),
                    )
                    .toList(),
                correctIndex: task.options.indexWhere(
                  (option) => option.correct,
                ),
                explanation: task.explanation,
                image: task.image,
                audio: task.audio,
              ),
            );
          }
        }
      }
      if (test['kind'] == 'mock') {
        final paper = ExamPaper(
          id: test['id'] as String,
          version: version.id,
          title: test['title'] as String,
          mode: test['scope'] == 'listening_reading'
              ? ExamMode.listeningReading
              : ExamMode.full,
          level: test['hsk_level_id'] as int,
          duration: Duration(seconds: test['duration_seconds'] as int),
          questions: questions,
        );
        paper.validate();
        papers.add(paper);
      }
    }
  }

  final DownloadedContent download;
  final String payload;
  late final List<Word> words;
  late final List<StudyCharacter> characters;
  late final Map<String, CatalogTask> tasks;
  late final List<CatalogLesson> lessons;
  late final List<ExamPaper> papers;
  late final List<DiagnosticQuestion> diagnostics;
  String get versionId => download.manifest.version.id;
}
