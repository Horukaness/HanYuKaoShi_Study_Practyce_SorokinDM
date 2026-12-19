import '../lessons/lesson_progress.dart';
import 'installed_catalog.dart';

class CatalogLessonProgress {
  CatalogLessonProgress(
    CatalogLesson lesson,
    String version,
    Iterable<CompletedExercise> results,
  ) : total = lesson.tasks.map((task) => task.id).toSet().length,
      completedIds = Set.unmodifiable(
        results
            .where(
              (result) =>
                  result.lessonId == lesson.id &&
                  result.contentVersion == version &&
                  lesson.tasks.any((task) => task.id == result.exerciseId),
            )
            .map((result) => result.exerciseId),
      );
  final int total;
  final Set<String> completedIds;
  int get completed => completedIds.length;
  bool get isComplete => total > 0 && completed == total;
  double get fraction => total == 0 ? 0 : completed / total;
}
