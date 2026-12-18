import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../storage/app_database.dart';

const learningTables = [
  '''CREATE TABLE IF NOT EXISTS learning_outbox(sequence INTEGER PRIMARY KEY AUTOINCREMENT,
    event_id TEXT NOT NULL UNIQUE,kind TEXT NOT NULL,entity_key TEXT NOT NULL,payload_json TEXT NOT NULL,
    request_json TEXT,status TEXT NOT NULL DEFAULT 'pending',UNIQUE(kind,entity_key))''',
  '''CREATE TABLE IF NOT EXISTS learning_sync_state(id INTEGER PRIMARY KEY CHECK(id=1),settings_revision INTEGER NOT NULL DEFAULT 0,backfilled INTEGER NOT NULL DEFAULT 0)''',
  'INSERT OR IGNORE INTO learning_sync_state(id) VALUES(1)',
];

class LearningQueue {
  LearningQueue(this.database);
  final AppDatabase database;
  Future<void> add(
    String kind,
    String entity,
    Map<String, dynamic> payload, {
    String? eventId,
  }) async {
    final identity = await database
        .customSelect(
          'SELECT capture_enabled FROM progress_identity WHERE id=1',
        )
        .getSingle();
    if (identity.read<int>('capture_enabled') == 0) return;
    await database.customStatement(
      'INSERT OR IGNORE INTO learning_outbox(event_id,kind,entity_key,payload_json) VALUES(?,?,?,?)',
      [eventId ?? const Uuid().v4(), kind, entity, jsonEncode(payload)],
    );
  }

  Future<void> settings() async {
    final level = await database
        .select(database.learningPreferences)
        .getSingleOrNull();
    final reminder = await database
        .select(database.reminderPreferences)
        .getSingleOrNull();
    await add('settings', const Uuid().v4(), {
      'level': level?.selectedLevel,
      'enabled': reminder?.enabled ?? false,
      'hour': reminder?.hour ?? 20,
      'minute': reminder?.minute ?? 0,
      'timeZone': 'Europe/Moscow',
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> backfill() async {
    final state = await database
        .customSelect('SELECT backfilled FROM learning_sync_state WHERE id=1')
        .getSingle();
    if (state.read<int>('backfilled') != 0) return;
    await database.transaction(() async {
      final cards = await database.select(database.srsCards).get();
      for (final card in cards) {
        final reviews =
            await (database.select(database.srsReviews)
                  ..where((r) => r.cardId.equals(card.id))
                  ..orderBy([(r) => OrderingTerm.asc(r.previousRevision)]))
                .get();
        await add('srs_add', card.id, {
          'itemType': card.itemType,
          'itemId': card.itemId,
          'occurredAt':
              (reviews.isEmpty ? card.dueAt : reviews.first.reviewedAt)
                  .toUtc()
                  .toIso8601String(),
        });
        for (final review in reviews) {
          await add('srs_review', review.id, {
            'itemType': card.itemType,
            'itemId': card.itemId,
            'revision': review.previousRevision,
            'rating': review.rating,
            'occurredAt': review.reviewedAt.toUtc().toIso8601String(),
          }, eventId: review.id);
        }
      }
      if (await database
                  .select(database.learningPreferences)
                  .getSingleOrNull() !=
              null ||
          await database
                  .select(database.reminderPreferences)
                  .getSingleOrNull() !=
              null) {
        await settings();
      }
      await database.customStatement(
        'UPDATE learning_sync_state SET backfilled=1 WHERE id=1',
      );
    });
  }
}
