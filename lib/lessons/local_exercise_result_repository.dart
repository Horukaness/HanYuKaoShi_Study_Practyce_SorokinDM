import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import 'exercise_result.dart';
import 'exercise_result_repository.dart';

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
          ),
          onConflict: DoNothing(target: [_database.exerciseResults.id]),
        );
  }

  @override
  Stream<List<ExerciseResult>> watchForLesson(String lessonId) {
    final query = _database.select(_database.exerciseResults)
      ..where((result) => result.lessonId.equals(lessonId))
      ..orderBy([
        (result) => OrderingTerm.desc(result.completedAt),
        (result) => OrderingTerm.desc(result.rowId),
      ])
      ..limit(5);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          ExerciseResult(
            id: row.id,
            lessonId: row.lessonId,
            exerciseId: row.exerciseId,
            contentVersion: row.contentVersion,
            selectedAnswer: row.selectedAnswer,
            correctAnswer: row.correctAnswer,
            completedAt: row.completedAt.toUtc(),
          ),
      ],
    );
  }
}
