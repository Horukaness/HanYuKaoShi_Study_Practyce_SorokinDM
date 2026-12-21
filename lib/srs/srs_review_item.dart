import '../dictionary/word.dart';
import '../characters/study_character.dart';
import 'srs_card.dart';
import 'srs_target.dart';

class SrsReviewItem {
  const SrsReviewItem({required Word this.word, required this.card})
    : character = null;
  const SrsReviewItem.character({
    required StudyCharacter this.character,
    required this.card,
  }) : word = null;

  final Word? word;
  final StudyCharacter? character;
  final SrsCard card;
  String get hanzi => word?.hanzi ?? character!.hanzi;
  String get pinyin => word?.pinyin ?? character!.pinyin;
  String get translation => word?.translation ?? character!.translation;
  int? get level => word?.hskLevel ?? character?.hskLevel;
  List<ExampleSentence> get examples =>
      word?.examples ?? character?.examples ?? const [];

  static SrsReviewItem resolve(
    SrsCard card,
    Map<String, Word> words, [
    List<StudyCharacter> characters = studyCharacters,
  ]) {
    switch (card.target.type) {
      case SrsItemType.word:
        final word = words[card.target.itemId];
        if (word == null) throw StateError('Слово отсутствует в словаре');
        return SrsReviewItem(word: word, card: card);
      case SrsItemType.character:
        final character = characters
            .where((c) => c.id == card.target.itemId)
            .single;
        return SrsReviewItem.character(character: character, card: card);
    }
  }
}
