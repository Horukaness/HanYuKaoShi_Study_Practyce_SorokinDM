import 'lesson.dart';

class CompletedExercise {
  const CompletedExercise({
    required this.lessonId,
    required this.exerciseId,
    required this.contentVersion,
  });

  final String lessonId;
  final String exerciseId;
  final String contentVersion;
}

class LessonProgress {
  const LessonProgress({required this.completed, required this.total});

  factory LessonProgress.forLesson(
    Lesson lesson,
    Iterable<CompletedExercise> results,
  ) {
    final requiredIds = lesson.exerciseIds.toSet();
    final completedIds = results
        .where(
          (result) =>
              result.lessonId == lesson.id &&
              result.contentVersion == lesson.contentVersion &&
              requiredIds.contains(result.exerciseId),
        )
        .map((result) => result.exerciseId)
        .toSet();
    return LessonProgress(
      completed: completedIds.length,
      total: requiredIds.length,
    );
  }

  final int completed;
  final int total;

  bool get isComplete => total > 0 && completed == total;
  double get fraction => total == 0 ? 0 : completed / total;
}
