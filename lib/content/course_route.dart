import '../lessons/lesson_progress.dart';
import 'catalog_lesson_progress.dart';
import 'installed_catalog.dart';

class CourseBlock {
  const CourseBlock(this.number, this.lessons, this.review);
  final int number;
  final List<CatalogLesson> lessons;
  final CatalogLesson? review;
  Iterable<CatalogLesson> get steps => [...lessons, ?review];
}

class CourseRoute {
  CourseRoute(InstalledCatalog catalog, this.level)
    : version = catalog.versionId {
    final vocabulary =
        catalog.lessons
            .where(
              (lesson) =>
                  lesson.level == level &&
                  lesson.stableKey.startsWith('vocabulary-'),
            )
            .toList()
          ..sort((a, b) => a.stableKey.compareTo(b.stableKey));
    final grammar = catalog.lessons
        .where(
          (lesson) =>
              lesson.level == level && lesson.stableKey.startsWith('grammar-'),
        )
        .toList();
    final ordered = <CatalogLesson>[];
    var grammarIndex = 0;
    for (var index = 0; index < vocabulary.length; index++) {
      ordered.add(vocabulary[index]);
      final target = (index + 1) * grammar.length ~/ vocabulary.length;
      while (grammarIndex < target) {
        ordered.add(grammar[grammarIndex++]);
      }
    }
    if (vocabulary.isEmpty) ordered.addAll(grammar);
    blocks = [];
    for (var start = 0; start < ordered.length; start += 5) {
      final number = start ~/ 5 + 1;
      final reviews = catalog.lessons.where(
        (lesson) =>
            lesson.stableKey ==
            'review-hsk$level-${number.toString().padLeft(3, '0')}',
      );
      blocks.add(
        CourseBlock(
          number,
          ordered.sublist(start, (start + 5).clamp(0, ordered.length)),
          reviews.isEmpty ? null : reviews.first,
        ),
      );
    }
  }

  final int level;
  final String version;
  late final List<CourseBlock> blocks;
  List<CatalogLesson> get steps =>
      blocks.expand((block) => block.steps).toList();

  bool complete(CatalogLesson lesson, Iterable<CompletedExercise> results) =>
      CatalogLessonProgress(lesson, version, results).isComplete;

  int completed(Iterable<CompletedExercise> results) =>
      steps.where((lesson) => complete(lesson, results)).length;

  CatalogLesson? next(Iterable<CompletedExercise> results) {
    for (final lesson in steps) {
      if (!complete(lesson, results)) return lesson;
    }
    return null;
  }
}
