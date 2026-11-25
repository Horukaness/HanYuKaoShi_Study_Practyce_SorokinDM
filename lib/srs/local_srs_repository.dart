import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import 'srs_card.dart';
import 'srs_overview.dart';
import 'srs_repository.dart';
import 'srs_review.dart';
import 'srs_scheduler.dart';

class LocalSrsRepository implements SrsRepository {
  LocalSrsRepository(this._database, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DateTime Function() _clock;
  final _scheduler = const SrsScheduler();

  @override
  Future<void> addWord(String wordId) async {
    await _database
        .into(_database.srsCards)
        .insert(
          SrsCardsCompanion.insert(wordId: wordId, dueAt: _clock().toUtc()),
          onConflict: DoNothing(target: [_database.srsCards.wordId]),
        );
  }

  @override
  Stream<SrsCard?> watchCard(String wordId) =>
      (_database.select(_database.srsCards)
            ..where((card) => card.wordId.equals(wordId)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _toCard(row));

  @override
  Future<SrsOverview> getOverview() {
    final now = _clock().toUtc();
    return _database.transaction(() async {
      final due =
          await (_database.select(_database.srsCards)
                ..where((card) => card.dueAt.isSmallerOrEqualValue(now))
                ..orderBy([
                  (card) => OrderingTerm.asc(card.dueAt),
                  (card) => OrderingTerm.asc(card.wordId),
                ]))
              .get();
      final next =
          await (_database.select(_database.srsCards)
                ..where((card) => card.dueAt.isBiggerThanValue(now))
                ..orderBy([(card) => OrderingTerm.asc(card.dueAt)])
                ..limit(1))
              .getSingleOrNull();
      final total = await _database
          .customSelect('SELECT COUNT(*) AS total FROM srs_cards')
          .getSingle();
      return SrsOverview(
        dueCards: due.map(_toCard).toList(),
        totalCards: total.read<int>('total'),
        nextReviewAt: next?.dueAt.toUtc(),
      );
    });
  }

  @override
  Future<SrsCard> review(SrsReview review) {
    return _database.transaction(() async {
      final previous = await (_database.select(
        _database.srsReviews,
      )..where((row) => row.id.equals(review.id))).getSingleOrNull();
      final row = await (_database.select(
        _database.srsCards,
      )..where((row) => row.wordId.equals(review.wordId))).getSingleOrNull();
      if (row == null) throw const SrsReviewConflict();
      if (previous != null) {
        if (previous.wordId != review.wordId ||
            previous.rating != review.rating.name ||
            previous.previousRevision != review.expectedRevision) {
          throw const SrsReviewConflict();
        }
        return _toCard(row);
      }
      if (row.revision != review.expectedRevision ||
          row.dueAt.isAfter(review.reviewedAt)) {
        throw const SrsReviewConflict();
      }
      final updated = _scheduler.schedule(
        _toCard(row),
        review.rating,
        review.reviewedAt,
      );
      await (_database.update(
        _database.srsCards,
      )..where((card) => card.wordId.equals(review.wordId))).write(
        SrsCardsCompanion(
          dueAt: Value(updated.dueAt),
          intervalDays: Value(updated.intervalDays),
          easeFactor: Value(updated.easeFactor),
          successfulReviews: Value(updated.successfulReviews),
          reviewCount: Value(updated.reviewCount),
          revision: Value(updated.revision),
          lastReviewedAt: Value(updated.lastReviewedAt),
        ),
      );
      await _database
          .into(_database.srsReviews)
          .insert(
            SrsReviewsCompanion.insert(
              id: review.id,
              wordId: review.wordId,
              rating: review.rating.name,
              previousRevision: review.expectedRevision,
              reviewedAt: review.reviewedAt.toUtc(),
              nextReviewAt: updated.dueAt,
            ),
          );
      return updated;
    });
  }

  SrsCard _toCard(SrsCardRow row) => SrsCard(
    wordId: row.wordId,
    dueAt: row.dueAt.toUtc(),
    intervalDays: row.intervalDays,
    easeFactor: row.easeFactor,
    successfulReviews: row.successfulReviews,
    reviewCount: row.reviewCount,
    revision: row.revision,
    lastReviewedAt: row.lastReviewedAt?.toUtc(),
  );
}
