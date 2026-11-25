import 'srs_card.dart';

class SrsOverview {
  const SrsOverview({
    required this.dueCards,
    required this.totalCards,
    this.nextReviewAt,
  });

  final List<SrsCard> dueCards;
  final int totalCards;
  final DateTime? nextReviewAt;
}
