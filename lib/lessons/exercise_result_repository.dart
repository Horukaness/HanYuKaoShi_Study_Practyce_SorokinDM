import 'exercise_result.dart';
import 'learning_statistics.dart';
import 'lesson_progress.dart';
import 'attempt_kind.dart';

abstract interface class ExerciseResultRepository {
  Future<void> save(ExerciseResult result);
  Stream<List<ExerciseResult>> watchForLesson(
    String lessonId, {
    int? limit = 5,
  });
  Stream<List<ExerciseResult>> watchHistory({
    int? limit = 30,
    AttemptKind? kind,
  });
  Stream<List<CompletedExercise>> watchCompletedExercises();
  Stream<LearningStatistics> watchStatistics();
}
