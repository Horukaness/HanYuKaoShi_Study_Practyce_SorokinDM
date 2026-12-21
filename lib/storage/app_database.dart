import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'content_tables.dart';
import 'progress_tables.dart';

import 'package:uuid/uuid.dart';

import '../progress/learning_queue.dart';

part 'app_database.g.dart';

@DataClassName('WordRow')
class Words extends Table {
  TextColumn get id => text().withLength(min: 1)();
  TextColumn get hanzi => text().withLength(min: 1)();
  TextColumn get pinyin => text().withLength(min: 1)();
  TextColumn get translation => text().withLength(min: 1)();
  IntColumn get hskLevel => integer()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (hsk_level BETWEEN 1 AND 4)',
    'CHECK (position >= 0)',
  ];
}

@DataClassName('WordCategoryRow')
class WordCategories extends Table {
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get categoryCode => text().withLength(min: 1)();

  @override
  Set<Column> get primaryKey => {wordId, categoryCode};
}

@DataClassName('WordExampleRow')
class WordExamples extends Table {
  TextColumn get id => text().withLength(min: 1)();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get hanzi => text().withLength(min: 1)();
  TextColumn get pinyin => text().withLength(min: 1)();
  TextColumn get translation => text().withLength(min: 1)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {wordId, position},
  ];

  @override
  List<String> get customConstraints => ['CHECK (position >= 0)'];
}

@DataClassName('ExerciseResultRow')
class ExerciseResults extends Table {
  TextColumn get id => text().withLength(min: 1)();
  TextColumn get lessonId => text().withLength(min: 1)();
  TextColumn get exerciseId => text().withLength(min: 1)();
  TextColumn get contentVersion => text().withLength(min: 1)();
  TextColumn get selectedAnswer => text().withLength(min: 1)();
  TextColumn get correctAnswer => text().withLength(min: 1)();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get exerciseType =>
      text().withDefault(const Constant('fillBlank'))();
  IntColumn get correctCount => integer().withDefault(const Constant(0))();
  IntColumn get questionCount => integer().withDefault(const Constant(1))();
  TextColumn get answersJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SrsCardRow')
class SrsCards extends Table {
  TextColumn get id => text().withLength(min: 1)();
  TextColumn get itemType => text()();
  TextColumn get itemId => text().withLength(min: 1)();
  DateTimeColumn get dueAt => dateTime()();
  RealColumn get intervalDays => real().withDefault(const Constant(0.0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get successfulReviews => integer().withDefault(const Constant(0))();
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {itemType, itemId},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK (item_type IN ('word', 'character'))",
    "CHECK (id = item_type || ':' || item_id)",
    'CHECK (interval_days >= 0)',
    'CHECK (ease_factor >= 1.3)',
    'CHECK (successful_reviews >= 0 AND review_count >= successful_reviews AND revision >= 0)',
  ];
}

@DataClassName('SrsReviewRow')
class SrsReviews extends Table {
  TextColumn get id => text().withLength(min: 1)();
  TextColumn get cardId =>
      text().references(SrsCards, #id, onDelete: KeyAction.cascade)();
  TextColumn get rating => text().withLength(min: 1)();
  IntColumn get previousRevision => integer()();
  DateTimeColumn get reviewedAt => dateTime()();
  DateTimeColumn get nextReviewAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ReminderPreferenceRow')
class ReminderPreferences extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  IntColumn get hour => integer().withDefault(const Constant(20))();
  IntColumn get minute => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (id = 1)',
    'CHECK (hour BETWEEN 0 AND 23)',
    'CHECK (minute BETWEEN 0 AND 59)',
  ];
}

@DataClassName('DiagnosticAttemptRow')
class DiagnosticAttempts extends Table {
  TextColumn get id => text().withLength(min: 1)();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get contentVersion => text().withLength(min: 1)();
  TextColumn get rubricVersion => text().withLength(min: 1)();
  IntColumn get recommendedLevel => integer()();
  IntColumn get correctCount => integer()();
  IntColumn get questionCount => integer()();
  TextColumn get responsesJson => text().withLength(min: 1)();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK (recommended_level BETWEEN 1 AND 3)',
    'CHECK (question_count > 0 AND correct_count >= 0 AND correct_count <= question_count)',
  ];
}

@DataClassName('ReadingDraftRow')
class ReadingDrafts extends Table {
  IntColumn get slot => integer().withDefault(const Constant(1))();
  TextColumn get attemptId => text().withLength(min: 1)();
  TextColumn get sessionJson => text().withLength(min: 1)();

  @override
  Set<Column> get primaryKey => {slot};

  @override
  List<String> get customConstraints => ['CHECK (slot = 1)'];
}

@DataClassName('DiagnosticDraftRow')
class DiagnosticDrafts extends Table {
  IntColumn get slot => integer().withDefault(const Constant(1))();
  TextColumn get attemptId => text().withLength(min: 1)();
  TextColumn get sessionJson => text().withLength(min: 1)();

  @override
  Set<Column> get primaryKey => {slot};

  @override
  List<String> get customConstraints => ['CHECK (slot = 1)'];
}

@DataClassName('ExamCorrectionRow')
class ExamCorrections extends Table {
  TextColumn get id => text().withLength(min: 1)();
  TextColumn get sourceResultId =>
      text().references(ExerciseResults, #id, onDelete: KeyAction.cascade)();
  TextColumn get questionId => text().withLength(min: 1)();
  IntColumn get selectedIndex => integer()();
  BoolColumn get isCorrect => boolean()();
  DateTimeColumn get answeredAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (selected_index >= 0)'];
}

@DataClassName('ExamAttemptRow')
class ExamAttempts extends Table {
  TextColumn get id => text().withLength(min: 1)();
  TextColumn get paperId => text().withLength(min: 1)();
  TextColumn get contentVersion => text().withLength(min: 1)();
  TextColumn get status => text()();
  TextColumn get sessionJson => text().withLength(min: 1)();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'completed'))",
  ];
}

class LearningPreferences extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get selectedLevel => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK (id = 1)',
    'CHECK (selected_level BETWEEN 1 AND 3)',
  ];
}

@DriftDatabase(
  tables: [
    Words,
    WordCategories,
    WordExamples,
    ExerciseResults,
    SrsCards,
    SrsReviews,
    ReminderPreferences,
    DiagnosticAttempts,
    ReadingDrafts,
    DiagnosticDrafts,
    ExamCorrections,
    ExamAttempts,
    LearningPreferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor, String name = 'hanyu'])
    : profileKey = name,
      super(
        executor ??
            driftDatabase(
              name: name,
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ),
      );

  final String profileKey;

  @override
  int get schemaVersion => 17;

  Future<void> _prepareProgress() async {
    for (final statement in progressTables) {
      await customStatement(statement);
    }
    await customStatement(
      'INSERT OR IGNORE INTO progress_identity(id,profile_key,device_id) VALUES(1,?,?)',
      [profileKey, const Uuid().v4()],
    );
    final identity = await customSelect(
      'SELECT profile_key FROM progress_identity WHERE id=1',
    ).getSingle();
    if (identity.read<String>('profile_key') != profileKey) {
      throw StateError('Хранилище принадлежит другому профилю');
    }
    for (final source in progressSources) {
      String values(String prefix) =>
          source.columns.map((column) => "'$column',$prefix$column").join(',');
      String capture(String prefix) =>
          '''INSERT OR IGNORE INTO progress_outbox
        (event_id,device_id,profile_key,kind,source_id,content_version,payload_json,created_at)
        SELECT lower(hex(randomblob(4)))||'-'||lower(hex(randomblob(2)))||'-4'||substr(lower(hex(randomblob(2))),2)||'-'||substr('89ab',abs(random()%4)+1,1)||substr(lower(hex(randomblob(2))),2)||'-'||lower(hex(randomblob(6))),
        device_id,profile_key,'${source.kind}',${prefix}id,$prefix${source.version},
        json_object(${values(prefix)}),strftime('%Y-%m-%dT%H:%M:%fZ','now')
        FROM progress_identity WHERE id=1 AND capture_enabled=1''';
      final condition = source.condition.replaceAllMapped(
        RegExp(r'\b(exercise_type|status)\b'),
        (match) => 'NEW.${match[0]}',
      );
      for (final operation in ['INSERT', if (source.kind == 'exam') 'UPDATE']) {
        await customStatement(
          '''CREATE TRIGGER IF NOT EXISTS queue_${source.table}_${operation.toLowerCase()}
          AFTER $operation ON ${source.table} WHEN $condition BEGIN ${capture('NEW.')}; END''',
        );
      }
      await customStatement(
        '''INSERT OR IGNORE INTO progress_outbox
        (event_id,device_id,profile_key,kind,source_id,content_version,payload_json,created_at)
        SELECT lower(hex(randomblob(4)))||'-'||lower(hex(randomblob(2)))||'-4'||substr(lower(hex(randomblob(2))),2)||'-'||substr('89ab',abs(random()%4)+1,1)||substr(lower(hex(randomblob(2))),2)||'-'||lower(hex(randomblob(6))),
        i.device_id,i.profile_key,'${source.kind}',s.id,s.${source.version},
        json_object(${values('s.')}),strftime('%Y-%m-%dT%H:%M:%fZ','now')
        FROM ${source.table} s CROSS JOIN progress_identity i WHERE i.id=1 AND (${source.condition})''',
      );
    }
    await linkStoredProgress(this);
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 17) {
        await migrator.alterTable(TableMigration(words));
      }
      if (from < 2) {
        await migrator.createTable(exerciseResults);
      } else if (from < 3) {
        await migrator.addColumn(exerciseResults, exerciseResults.exerciseType);
        await migrator.addColumn(exerciseResults, exerciseResults.correctCount);
        await migrator.addColumn(
          exerciseResults,
          exerciseResults.questionCount,
        );
        await migrator.addColumn(exerciseResults, exerciseResults.answersJson);
        await customStatement(
          'UPDATE exercise_results SET correct_count = CASE WHEN selected_answer = correct_answer THEN 1 ELSE 0 END',
        );
      }
      if (from < 4) {
        await migrator.createTable(srsCards);
        await migrator.createTable(srsReviews);
      }
      if (from < 5) {
        await migrator.createTable(reminderPreferences);
      }
      if (from < 6) {
        await migrator.createTable(diagnosticAttempts);
      }
      if (from < 7) {
        await migrator.createTable(readingDrafts);
      }
      if (from < 8) {
        await migrator.createTable(diagnosticDrafts);
      }
      if (from < 9) {
        await migrator.createTable(examCorrections);
      }
      if (from >= 9 && from < 11) {
        await customStatement(
          'ALTER TABLE reading_corrections RENAME TO exam_corrections',
        );
      }
      if (from < 10) {
        await migrator.createTable(examAttempts);
      }
      if (from >= 4 && from < 12) {
        await customStatement(
          'ALTER TABLE srs_reviews RENAME TO legacy_srs_reviews',
        );
        await customStatement(
          'ALTER TABLE srs_cards RENAME TO legacy_srs_cards',
        );
        await migrator.createTable(srsCards);
        await migrator.createTable(srsReviews);
        await customStatement('''INSERT INTO srs_cards
          (id, item_type, item_id, due_at, interval_days, ease_factor,
           successful_reviews, review_count, revision, last_reviewed_at)
          SELECT 'word:' || word_id, 'word', word_id, due_at, interval_days,
           ease_factor, successful_reviews, review_count, revision, last_reviewed_at
          FROM legacy_srs_cards''');
        await customStatement('''INSERT INTO srs_reviews
          (id, card_id, rating, previous_revision, reviewed_at, next_review_at)
          SELECT id, 'word:' || word_id, rating, previous_revision, reviewed_at,
           next_review_at FROM legacy_srs_reviews''');
        await customStatement('DROP TABLE legacy_srs_reviews');
        await customStatement('DROP TABLE legacy_srs_cards');
      }
      if (from < 13) {
        await customStatement(
          '''CREATE TABLE IF NOT EXISTS learning_preferences (
          id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
          selected_level INTEGER NOT NULL,
          CHECK (id = 1), CHECK (selected_level BETWEEN 1 AND 3))''',
        );
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      for (final statement in contentTables) {
        await customStatement(statement);
      }
      await transaction(_prepareProgress);
      for (final statement in learningTables) {
        await customStatement(statement);
      }
      await customStatement(
        "CREATE UNIQUE INDEX IF NOT EXISTS exam_active_paper ON exam_attempts(paper_id) WHERE status = 'draft'",
      );
    },
  );
}
