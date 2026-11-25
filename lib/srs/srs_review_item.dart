import '../dictionary/word.dart';
import 'srs_card.dart';

class SrsReviewItem {
  const SrsReviewItem({required this.word, required this.card});

  final Word word;
  final SrsCard card;
}
