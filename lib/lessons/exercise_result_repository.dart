import 'exercise_result.dart';
import 'learning_statistics.dart';
import 'lesson_progress.dart';

abstract interface class ExerciseResultRepository {
  Future<void> save(ExerciseResult result);
  Stream<List<ExerciseResult>> watchForLesson(String lessonId);
  Stream<List<ExerciseResult>> watchHistory({int? limit = 30});
  Stream<List<CompletedExercise>> watchCompletedExercises();
  Stream<LearningStatistics> watchStatistics();
}
