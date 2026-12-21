import '../content/installed_catalog.dart';
import 'lesson_progress.dart';
import 'local_lessons.dart';

LessonProgress lessonSummary(
  Iterable<CompletedExercise> results,
  InstalledCatalog? catalog, {
  int? level,
}) {
  final done = {
    for (final result in results)
      (result.contentVersion, result.lessonId, result.exerciseId),
  };
  var total = 0;
  var completed = 0;
  void count(int hsk, String version, String id, Iterable<String> tasks) {
    if (level != null && level != hsk) return;
    total++;
    if (tasks.isNotEmpty &&
        tasks.every((task) => done.contains((version, id, task)))) {
      completed++;
    }
  }

  if (catalog == null) {
    for (final lesson in localLessons) {
      count(
        lesson.hskLevel,
        lesson.contentVersion,
        lesson.id,
        lesson.exerciseIds,
      );
    }
  } else {
    for (final lesson in catalog.lessons) {
      count(
        lesson.level,
        catalog.versionId,
        lesson.id,
        lesson.tasks.map((t) => t.id),
      );
    }
  }
  return LessonProgress(completed: completed, total: total);
}
