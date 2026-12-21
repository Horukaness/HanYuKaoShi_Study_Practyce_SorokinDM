import '../characters/study_character.dart';
import '../dictionary/word_repository.dart';
import '../lessons/lesson.dart';
import '../lessons/thematic_lessons.dart';
import '../srs/srs_repository.dart';
import '../srs/srs_target.dart';
import '../srs/srs_review_item.dart';
import '../content/installed_catalog.dart';
import '../content/content_integrity.dart';

enum QuickStage { reviews, exercise, handwriting }

class QuickSessionPlan {
  const QuickSessionPlan({
    this.lesson,
    this.catalog,
    this.catalogLesson,
    this.catalogTask,
    required this.reviews,
    required this.character,
  });

  final Lesson? lesson;
  final InstalledCatalog? catalog;
  final CatalogLesson? catalogLesson;
  final CatalogTask? catalogTask;
  final List<SrsReviewItem> reviews;
  final StudyCharacter? character;
  String get title => catalogLesson?.title ?? lesson!.title;
  String get lessonId => catalogLesson?.id ?? lesson!.id;
  String get taskId => catalogTask?.id ?? lesson!.exercise.id;
  String get version => catalog?.versionId ?? lesson!.contentVersion;

  List<QuickStage> get stages => [
    if (reviews.isNotEmpty) QuickStage.reviews,
    QuickStage.exercise,
    if (character != null) QuickStage.handwriting,
  ];

  static Future<QuickSessionPlan> load({
    required int level,
    required WordRepository words,
    required SrsRepository srs,
    DateTime? date,
    InstalledCatalog? catalog,
    List<StudyCharacter>? characters,
  }) async {
    final lessons = thematicLessons
        .where((lesson) => lesson.hskLevel == level)
        .toList();
    final day = (date ?? DateTime.now()).day;
    CatalogLesson? selectedLesson;
    CatalogTask? selectedTask;
    if (catalog != null) {
      final candidates = [
        for (final lesson in catalog.lessons)
          for (final task in lesson.tasks)
            if (task.level == level) (lesson, task),
      ];
      for (var offset = 0; offset < candidates.length; offset++) {
        final (lesson, task) =
            candidates[(day - 1 + offset) % candidates.length];
        try {
          await ContentIntegrity(catalog.download).verifyFiles(task.media);
          selectedLesson = lesson;
          selectedTask = task;
          break;
        } catch (_) {
          continue;
        }
      }
      if (selectedTask == null) {
        throw StateError('В пакете нет доступных заданий этого уровня');
      }
    } else if (lessons.isEmpty) {
      throw StateError('Нет заданий для этого уровня');
    }
    final available = {
      for (final word in await words.getWords()) word.id: word,
    };
    final overview = await srs.getOverview();
    final reviews = <SrsReviewItem>[];
    for (final card in overview.dueCards) {
      if (card.target.type == SrsItemType.character) {
        final matches = (characters ?? catalog?.characters ?? studyCharacters)
            .where(
              (item) => item.id == card.target.itemId && item.hskLevel <= level,
            );
        if (matches.length == 1) {
          reviews.add(
            SrsReviewItem.character(character: matches.single, card: card),
          );
        }
        if (reviews.length == 3) break;
        continue;
      }
      final word = available[card.target.itemId];
      if (word == null) {
        continue;
      }
      if (word.hskLevel != level) continue;
      reviews.add(SrsReviewItem(word: word, card: card));
      if (reviews.length == 3) break;
    }
    final writing = (catalog?.characters ?? studyCharacters)
        .where((item) => item.hskLevel <= level)
        .toList();
    return QuickSessionPlan(
      lesson: catalog == null ? lessons[(day - 1) % lessons.length] : null,
      catalog: catalog,
      catalogLesson: selectedLesson,
      catalogTask: selectedTask,
      reviews: reviews,
      character: writing.isEmpty
          ? null
          : writing[(day + level - 2) % writing.length],
    );
  }
}
