import 'dart:math' as math;

import 'srs_card.dart';
import 'srs_review.dart';

class SrsScheduler {
  const SrsScheduler();

  SrsCard schedule(SrsCard card, SrsRating rating, DateTime reviewedAt) {
    var interval = card.intervalDays;
    var ease = card.easeFactor;
    var successfulReviews = card.successfulReviews;
    switch (rating) {
      case SrsRating.again:
        interval = 0;
        ease -= 0.2;
        successfulReviews = 0;
      case SrsRating.hard:
        interval = interval == 0 ? 0.5 : math.max(0.5, interval * 1.2);
        ease -= 0.15;
        successfulReviews++;
      case SrsRating.good:
        interval = successfulReviews == 0
            ? 1
            : successfulReviews == 1
            ? 3
            : math.max(interval + 1, interval * ease);
        successfulReviews++;
      case SrsRating.easy:
        interval = interval == 0
            ? 4
            : math.max(interval + 1, interval * ease * 1.3);
        ease += 0.15;
        successfulReviews++;
    }
    interval = interval.clamp(0, 3650).toDouble();
    ease = ease.clamp(1.3, 3).toDouble();
    final delay = rating == SrsRating.again
        ? const Duration(minutes: 10)
        : Duration(minutes: (interval * Duration.minutesPerDay).round());
    return SrsCard(
      wordId: card.wordId,
      dueAt: reviewedAt.toUtc().add(delay),
      intervalDays: interval,
      easeFactor: ease,
      successfulReviews: successfulReviews,
      reviewCount: card.reviewCount + 1,
      revision: card.revision + 1,
      lastReviewedAt: reviewedAt.toUtc(),
    );
  }
}
