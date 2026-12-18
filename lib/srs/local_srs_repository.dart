import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import '../progress/learning_queue.dart';
import '../characters/study_character.dart';
import 'srs_target.dart';
import 'srs_card.dart';
import 'srs_overview.dart';
import 'srs_repository.dart';
import 'srs_review.dart';
import 'srs_scheduler.dart';

class LocalSrsRepository implements SrsRepository {
  LocalSrsRepository(
    this._database, {
    DateTime Function()? clock,
    List<StudyCharacter> Function()? characters,
  }) : _clock = clock ?? DateTime.now,
       _characters = characters ?? (() => studyCharacters);

  final List<StudyCharacter> Function() _characters;

  final AppDatabase _database;
  final DateTime Function() _clock;
  final _scheduler = const SrsScheduler();

  @override
  Future<void> addWord(String wordId) async {
    final word = await (_database.select(
      _database.words,
    )..where((row) => row.id.equals(wordId))).getSingleOrNull();
    if (word == null) throw StateError('Слово отсутствует в словаре');
    await _add(SrsTarget.word(wordId));
  }

  @override
  Future<void> addCharacter(String characterId) async {
    if (!_characters().any((character) => character.id == characterId)) {
      throw ArgumentError.value(characterId, 'characterId');
    }
    await _add(SrsTarget.character(characterId));
  }

  Future<void> _add(SrsTarget target) async {
    await _database.transaction(() async {
      await _database
          .into(_database.srsCards)
          .insert(
            SrsCardsCompanion.insert(
              id: target.key,
              itemType: target.type.name,
              itemId: target.itemId,
              dueAt: _clock().toUtc(),
            ),
            onConflict: DoNothing(target: [_database.srsCards.id]),
          );
      final row = await (_database.select(
        _database.srsCards,
      )..where((r) => r.id.equals(target.key))).getSingle();
      await LearningQueue(_database).add('srs_add', target.key, {
        'itemType': target.type.name,
        'itemId': target.itemId,
        'occurredAt': row.dueAt.toUtc().toIso8601String(),
      });
    });
  }

  @override
  Stream<SrsCard?> watchCard(SrsTarget target) =>
      (_database.select(_database.srsCards)
            ..where((card) => card.id.equals(target.key)))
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
                  (card) => OrderingTerm.asc(card.id),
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
    if (review.id.isEmpty || review.expectedRevision < 0) {
      throw const SrsReviewConflict();
    }
    return _database.transaction(() async {
      final previous = await (_database.select(
        _database.srsReviews,
      )..where((row) => row.id.equals(review.id))).getSingleOrNull();
      final row = await (_database.select(
        _database.srsCards,
      )..where((row) => row.id.equals(review.target.key))).getSingleOrNull();
      if (row == null) throw const SrsReviewConflict();
      if (previous != null) {
        if (previous.cardId != review.target.key ||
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
      )..where((card) => card.id.equals(review.target.key))).write(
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
              cardId: review.target.key,
              rating: review.rating.name,
              previousRevision: review.expectedRevision,
              reviewedAt: review.reviewedAt.toUtc(),
              nextReviewAt: updated.dueAt,
            ),
          );
      await LearningQueue(_database).add('srs_review', review.id, {
        'itemType': review.target.type.name,
        'itemId': review.target.itemId,
        'revision': review.expectedRevision,
        'rating': review.rating.name,
        'occurredAt': review.reviewedAt.toUtc().toIso8601String(),
      }, eventId: review.id);
      return updated;
    });
  }

  SrsCard _toCard(SrsCardRow row) => SrsCard(
    target: SrsTarget(SrsItemType.values.byName(row.itemType), row.itemId),
    dueAt: row.dueAt.toUtc(),
    intervalDays: row.intervalDays,
    easeFactor: row.easeFactor,
    successfulReviews: row.successfulReviews,
    reviewCount: row.reviewCount,
    revision: row.revision,
    lastReviewedAt: row.lastReviewedAt?.toUtc(),
  );
}
