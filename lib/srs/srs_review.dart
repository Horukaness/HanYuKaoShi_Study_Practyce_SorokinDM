import 'package:uuid/uuid.dart';

import 'srs_card.dart';
import 'srs_target.dart';

enum SrsRating {
  again('Не помню'),
  hard('Трудно'),
  good('Помню'),
  easy('Легко');

  const SrsRating(this.label);

  final String label;
}

class SrsReview {
  const SrsReview({
    required this.id,
    required this.target,
    required this.rating,
    required this.expectedRevision,
    required this.reviewedAt,
  });

  factory SrsReview.forCard(SrsCard card, SrsRating rating) => SrsReview(
    id: const Uuid().v4(),
    target: card.target,
    rating: rating,
    expectedRevision: card.revision,
    reviewedAt: DateTime.now().toUtc(),
  );

  final String id;
  final SrsTarget target;
  final SrsRating rating;
  final int expectedRevision;
  final DateTime reviewedAt;
}

class SrsReviewConflict implements Exception {
  const SrsReviewConflict();
}
