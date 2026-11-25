class SrsCard {
  const SrsCard({
    required this.wordId,
    required this.dueAt,
    required this.intervalDays,
    required this.easeFactor,
    required this.successfulReviews,
    required this.reviewCount,
    required this.revision,
    this.lastReviewedAt,
  });

  final String wordId;
  final DateTime dueAt;
  final double intervalDays;
  final double easeFactor;
  final int successfulReviews;
  final int reviewCount;
  final int revision;
  final DateTime? lastReviewedAt;
}
