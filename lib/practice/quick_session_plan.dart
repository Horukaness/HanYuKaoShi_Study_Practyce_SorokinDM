import '../characters/study_character.dart';
import '../dictionary/word_repository.dart';
import '../lessons/lesson.dart';
import '../lessons/thematic_lessons.dart';
import '../srs/srs_repository.dart';
import '../srs/srs_target.dart';
import '../srs/srs_review_item.dart';

enum QuickStage { reviews, exercise, handwriting }

class QuickSessionPlan {
  const QuickSessionPlan({
    required this.lesson,
    required this.reviews,
    required this.character,
  });

  final Lesson lesson;
  final List<SrsReviewItem> reviews;
  final StudyCharacter character;

  List<QuickStage> get stages => [
    if (reviews.isNotEmpty) QuickStage.reviews,
    QuickStage.exercise,
    QuickStage.handwriting,
  ];

  static Future<QuickSessionPlan> load({
    required int level,
    required WordRepository words,
    required SrsRepository srs,
    DateTime? date,
  }) async {
    final lessons = thematicLessons
        .where((lesson) => lesson.hskLevel == level)
        .toList();
    if (lessons.isEmpty) throw StateError('Нет заданий для этого уровня');
    final available = {
      for (final word in await words.getWords()) word.id: word,
    };
    final overview = await srs.getOverview();
    final reviews = <SrsReviewItem>[];
    for (final card in overview.dueCards) {
      if (card.target.type != SrsItemType.word) continue;
      final word = available[card.target.itemId];
      if (word == null) {
        throw StateError('Не удалось загрузить слово повторения');
      }
      if (word.hskLevel != level) continue;
      reviews.add(SrsReviewItem(word: word, card: card));
      if (reviews.length == 3) break;
    }
    final day = (date ?? DateTime.now()).day;
    return QuickSessionPlan(
      lesson: lessons[(day - 1) % lessons.length],
      reviews: reviews,
      character: studyCharacters[(day + level - 2) % studyCharacters.length],
    );
  }
}
