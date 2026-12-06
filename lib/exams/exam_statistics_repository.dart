import 'dart:convert';

import '../lessons/attempt_kind.dart';
import '../lessons/exercise_type.dart';
import '../storage/app_database.dart';
import 'exam_paper.dart';
import 'exam_session.dart';
import 'hsk1_reading.dart';

class ExamStatisticsEntry {
  ExamStatisticsEntry({
    required this.attemptId,
    required this.title,
    required this.level,
    required this.kind,
    required this.completedAt,
    required this.sections,
    this.previousScore,
    this.hasSavedPaper = false,
  });

  final String attemptId;
  final String title;
  final int level;
  final AttemptKind kind;
  final DateTime completedAt;
  final List<ExamSectionScore> sections;
  final double? previousScore;
  final bool hasSavedPaper;
  double get score =>
      sections.fold(0, (total, section) => total + section.score);
  int get maximum =>
      sections.fold(0, (total, section) => total + section.maximum);
  double? get change => previousScore == null ? null : score - previousScore!;
}

abstract interface class ExamStatisticsRepository {
  Stream<List<ExamStatisticsEntry>> watchAttempts();
}

class LocalExamStatisticsRepository implements ExamStatisticsRepository {
  LocalExamStatisticsRepository(this._database);
  final AppDatabase _database;

  @override
  Stream<List<ExamStatisticsEntry>> watchAttempts() => _database
      .customSelect(
        '''
    SELECT r.id, r.lesson_id, r.content_version, r.exercise_type, r.completed_at,
      r.correct_count, r.question_count, a.session_json
    FROM exercise_results r LEFT JOIN exam_attempts a ON a.id = r.id AND a.status = 'completed'
    WHERE r.exercise_type IN ('mockExam', 'readingExam', 'examSection')
    ORDER BY r.completed_at ASC, r.rowid ASC''',
        readsFrom: {_database.exerciseResults, _database.examAttempts},
      )
      .watch()
      .map((rows) {
        final previous = <String, double>{};
        final entries = <ExamStatisticsEntry>[];
        for (final row in rows) {
          final type = ExerciseType.values.byName(
            row.read<String>('exercise_type'),
          );
          final id = row.read<String>('id');
          final version = row.read<String>('content_version');
          final lesson = row.read<String>('lesson_id');
          final key = '${type.name}/$lesson/$version';
          late ExamStatisticsEntry entry;
          if (type == ExerciseType.mockExam ||
              type == ExerciseType.examSection) {
            final json = row.readNullable<String>('session_json');
            if (json == null) {
              throw const FormatException('Нет сохранённого варианта экзамена');
            }
            final session = ExamSession.fromJson(
              jsonDecode(json) as Map<String, dynamic>,
            );
            if (!session.isFinished ||
                session.id != id ||
                session.paper.version != version ||
                session.paper.id != lesson ||
                session.result.exerciseType != type) {
              throw const FormatException('Результат не соответствует попытке');
            }
            entry = ExamStatisticsEntry(
              attemptId: id,
              title: session.paper.title,
              level: session.paper.level,
              kind: AttemptKind.forType(type),
              completedAt: session.finishedAt!,
              sections: List.unmodifiable(session.scores),
              previousScore: previous[key],
              hasSavedPaper: true,
            );
          } else {
            final count = row.read<int>('question_count');
            final correct = row.read<int>('correct_count');
            if (lesson != hsk1ReadingId ||
                count <= 0 ||
                correct < 0 ||
                correct > count) {
              throw const FormatException('Неверные данные раздела экзамена');
            }
            entry = ExamStatisticsEntry(
              attemptId: id,
              title: 'HSK 1 · Чтение',
              level: 1,
              kind: AttemptKind.examSection,
              completedAt: DateTime.fromMillisecondsSinceEpoch(
                row.read<int>('completed_at') * 1000,
                isUtc: true,
              ),
              sections: [ExamSectionScore(ExamSection.reading, correct, count)],
              previousScore: previous[key],
            );
          }
          previous[key] = entry.score;
          entries.add(entry);
        }
        return List.unmodifiable(entries.reversed);
      });
}
