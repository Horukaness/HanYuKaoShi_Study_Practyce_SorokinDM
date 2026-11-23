import 'exercise_result.dart';

abstract interface class ExerciseResultRepository {
  Future<void> save(ExerciseResult result);
  Stream<List<ExerciseResult>> watchForLesson(String lessonId);
}
