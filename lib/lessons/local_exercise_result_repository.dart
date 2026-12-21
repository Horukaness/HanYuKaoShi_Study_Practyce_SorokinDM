import 'dart:convert';

import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import 'exercise_result.dart';
import 'exercise_answer.dart';
import 'exercise_type.dart';
import 'learning_statistics.dart';
import 'lesson_progress.dart';
import 'exercise_result_repository.dart';
import 'attempt_kind.dart';

class LocalExerciseResultRepository implements ExerciseResultRepository {
  LocalExerciseResultRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(ExerciseResult result) async {
    await _database
        .into(_database.exerciseResults)
        .insert(
          ExerciseResultsCompanion.insert(
            id: result.id,
            lessonId: result.lessonId,
            exerciseId: result.exerciseId,
            contentVersion: result.contentVersion,
            selectedAnswer: result.selectedAnswer,
            correctAnswer: result.correctAnswer,
            completedAt: result.completedAt.toUtc(),
            exerciseType: Value(result.exerciseType.name),
            correctCount: Value(result.correctAnswers),
            questionCount: Value(result.totalQuestions),
            answersJson: Value(
              jsonEncode(
                result.answers.map((answer) => answer.toJson()).toList(),
              ),
            ),
          ),
          onConflict: DoNothing(target: [_database.exerciseResults.id]),
        );
  }

  @override
  Stream<List<ExerciseResult>> watchForLesson(
    String lessonId, {
    int? limit = 5,
  }) {
    if (limit != null && limit < 1) throw ArgumentError.value(limit, 'limit');
    final query = _database.select(_database.exerciseResults)
      ..where((result) => result.lessonId.equals(lessonId))
      ..orderBy([
        (result) => OrderingTerm.desc(result.completedAt),
        (result) => OrderingTerm.desc(result.rowId),
      ]);
    if (limit != null) query.limit(limit);
    return query.watch().map((rows) => rows.map(_toResult).toList());
  }

  @override
  Stream<List<ExerciseResult>> watchHistory({
    int? limit = 30,
    AttemptKind? kind,
  }) {
    if (limit != null && limit < 1) throw ArgumentError.value(limit, 'limit');
    final query = _database.select(_database.exerciseResults)
      ..orderBy([
        (result) => OrderingTerm.desc(result.completedAt),
        (result) => OrderingTerm.desc(result.rowId),
      ]);
    if (kind != null) {
      final types = ExerciseType.values
          .where((type) => AttemptKind.forType(type) == kind)
          .map((type) => type.name);
      query.where((row) => row.exerciseType.isIn(types));
    }
    if (limit != null) query.limit(limit);
    return query.watch().map((rows) => rows.map(_toResult).toList());
  }

  @override
  Stream<List<CompletedExercise>> watchCompletedExercises() {
    return _database
        .customSelect(
          "SELECT DISTINCT lesson_id, exercise_id, content_version FROM exercise_results WHERE correct_count = question_count AND exercise_type NOT IN ('mistakeReview', 'readingExam', 'mockExam', 'examSection')",
          readsFrom: {_database.exerciseResults},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              CompletedExercise(
                lessonId: row.read<String>('lesson_id'),
                exerciseId: row.read<String>('exercise_id'),
                contentVersion: row.read<String>('content_version'),
              ),
          ],
        );
  }

  @override
  Stream<LearningStatistics> watchStatistics() {
    return _database
        .customSelect(
          '''SELECT COUNT(*) AS attempts,
          COALESCE(SUM(correct_count), 0) AS correct_answers,
          COALESCE(SUM(question_count), 0) AS total_questions,
          COUNT(DISTINCT date(completed_at, 'unixepoch', 'localtime')) AS study_days
        FROM exercise_results''',
          readsFrom: {_database.exerciseResults},
        )
        .watchSingle()
        .map(
          (row) => LearningStatistics(
            attempts: row.read<int>('attempts'),
            correctAnswers: row.read<int>('correct_answers'),
            totalQuestions: row.read<int>('total_questions'),
            studyDays: row.read<int>('study_days'),
          ),
        );
  }

  ExerciseResult _toResult(ExerciseResultRow row) {
    final answers = (jsonDecode(row.answersJson) as List)
        .map(
          (answer) =>
              ExerciseAnswer.fromJson(Map<String, dynamic>.from(answer as Map)),
        )
        .toList();
    return ExerciseResult(
      id: row.id,
      lessonId: row.lessonId,
      exerciseId: row.exerciseId,
      contentVersion: row.contentVersion,
      selectedAnswer: row.selectedAnswer,
      correctAnswer: row.correctAnswer,
      completedAt: row.completedAt.toUtc(),
      exerciseType: ExerciseType.values.byName(row.exerciseType),
      answers: List.unmodifiable(answers),
    );
  }
}
