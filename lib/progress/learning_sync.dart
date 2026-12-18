import 'dart:convert';

import 'package:drift/drift.dart';

import '../accounts/account_repository.dart';
import '../accounts/api_client.dart';
import '../storage/app_database.dart';
import 'learning_queue.dart';

class LearningSync {
  LearningSync(this.database, this.account, this.storageKey);
  final AppDatabase database;
  final AccountRepository account;
  final String storageKey;
  int conflicts = 0;
  Future<void> synchronize() async {
    await LearningQueue(database).backfill();
    final events = await database
        .customSelect(
          "SELECT * FROM learning_outbox WHERE status='pending' ORDER BY sequence",
        )
        .get();
    final identity = await database
        .customSelect('SELECT device_id FROM progress_identity WHERE id=1')
        .getSingle();
    for (final event in events) {
      final kind = event.read<String>('kind');
      final payload = jsonDecode(
        event.read<String>('payload_json'),
      ) as Map<String, dynamic>;
      Map<String, dynamic> body;
      if (event.readNullable<String>('request_json') case final saved?) {
        body = jsonDecode(saved) as Map<String, dynamic>;
      } else {
        String? itemId;
        if (kind != 'settings') {
          final links = await database
              .customSelect(
                'SELECT DISTINCT study_item_id FROM content_links WHERE server=? AND kind=? AND local_id=? AND study_item_id IS NOT NULL',
                variables: [
                  Variable(account.session!.server.toString()),
                  Variable(payload['itemType'] as String),
                  Variable(payload['itemId'] as String),
                ],
              )
              .get();
          if (links.length != 1) continue;
          itemId = links.single.read<String>('study_item_id');
        }
        final state = await database
            .customSelect(
              'SELECT settings_revision FROM learning_sync_state WHERE id=1',
            )
            .getSingle();
        body = {
          'eventId': event.read<String>('event_id'),
          'deviceId': identity.read<String>('device_id'),
          'kind': kind,
          'itemId': itemId,
          'revision': kind == 'settings'
              ? state.read<int>('settings_revision')
              : payload['revision'] ?? 0,
          'rating': payload['rating'],
          'occurredAt': payload['occurredAt'],
          'level': payload['level'],
          'enabled': payload['enabled'] ?? false,
          'hour': payload['hour'] ?? 20,
          'minute': payload['minute'] ?? 0,
          'timeZone': payload['timeZone'] ?? 'Europe/Moscow',
        };
        await database.customStatement(
          'UPDATE learning_outbox SET request_json=? WHERE event_id=?',
          [jsonEncode(body), body['eventId']],
        );
      }
      try {
        final response = await account.authorizedRequest(
          '/api/progress/learning',
          method: 'POST',
          body: body,
          storageKey: storageKey,
        );
        if (response['confirmed'] != true ||
            response['eventId'] != body['eventId']) {
          throw const ApiException(
            'Событие обучения не подтверждено сервером.',
          );
        }
        await database.transaction(() async {
          await database.customStatement(
            "UPDATE learning_outbox SET status='confirmed' WHERE event_id=?",
            [body['eventId']],
          );
          if (kind == 'settings') {
            await database.customStatement(
              'UPDATE learning_sync_state SET settings_revision=? WHERE id=1',
              [response['revision']],
            );
          }
        });
      } on ApiException catch (error) {
        if (error.status != 409) rethrow;
        await database.customStatement(
          "UPDATE learning_outbox SET status='conflict' WHERE event_id=?",
          [body['eventId']],
        );
        if (kind == 'srs_review') {
          await database.customStatement(
            "UPDATE learning_outbox SET status='conflict' WHERE kind='srs_review' AND status='pending' AND json_extract(payload_json,'\$.itemId')=? AND json_extract(payload_json,'\$.itemType')=?",
            [payload['itemId'], payload['itemType']],
          );
        }
      }
    }
    await receive();
    conflicts =
        (await database
                .customSelect(
                  "SELECT count(*) AS total FROM learning_outbox WHERE status='conflict'",
                )
                .getSingle())
            .read<int>('total');
  }

  Future<void> receive() async {
    final state = await account.authorizedRequest(
      '/api/progress/learning',
      storageKey: storageKey,
      maxResponseBytes: 8 * 1024 * 1024,
    );
    if (state['userId'] != account.session?.profile.id ||
        state['schemaVersion'] != 2) {
      throw const ApiException('Получен прогресс другой учётной записи.');
    }
    await database.transaction(() async {
      final settings = state['settings'] as Map<String, dynamic>?;
      if (settings != null) {
        await database.customStatement(
          'UPDATE learning_sync_state SET settings_revision=? WHERE id=1',
          [settings['revision']],
        );
        final pending =
            (await database
                    .customSelect(
                      "SELECT count(*) AS total FROM learning_outbox WHERE kind='settings' AND status='pending'",
                    )
                    .getSingle())
                .read<int>('total');
        if (pending == 0) {
          final level = settings['target_level'] as int?;
          if (level != null) {
            await database
                .into(database.learningPreferences)
                .insertOnConflictUpdate(
                  LearningPreferencesCompanion.insert(
                    id: const Value(1),
                    selectedLevel: level,
                  ),
                );
          } else {
            await database.delete(database.learningPreferences).go();
          }
          await database
              .into(database.reminderPreferences)
              .insertOnConflictUpdate(
                ReminderPreferencesCompanion.insert(
                  id: const Value(1),
                  enabled: Value(settings['reminders_enabled'] as bool),
                  hour: Value(settings['reminder_hour'] as int),
                  minute: Value(settings['reminder_minute'] as int),
                ),
              );
        }
      }
      for (final remote
          in (state['srsStates'] as List).cast<Map<String, dynamic>>()) {
        final matches = await database
            .customSelect(
              'SELECT DISTINCT kind,local_id FROM content_links WHERE server=? AND study_item_id=?',
              variables: [
                Variable(account.session!.server.toString()),
                Variable(remote['item_id'] as String),
              ],
            )
            .get();
        if (matches.length != 1) continue;
        final type = matches.single.read<String>('kind'),
            item = matches.single.read<String>('local_id');
        final pending = await database
            .customSelect(
              "SELECT 1 FROM learning_outbox WHERE kind='srs_review' AND status='pending' AND json_extract(payload_json,'\$.itemId')=? AND json_extract(payload_json,'\$.itemType')=? LIMIT 1",
              variables: [Variable(item), Variable(type)],
            )
            .getSingleOrNull();
        if (pending != null) continue;
        await database
            .into(database.srsCards)
            .insertOnConflictUpdate(
              SrsCardsCompanion.insert(
                id: '$type:$item',
                itemType: type,
                itemId: item,
                dueAt: DateTime.parse(remote['due_at'] as String).toUtc(),
                intervalDays: Value(
                  (remote['interval_days'] as num).toDouble(),
                ),
                easeFactor: Value((remote['ease_factor'] as num).toDouble()),
                successfulReviews: Value(remote['successful_reviews'] as int),
                reviewCount: Value(remote['review_count'] as int),
                revision: Value(remote['revision'] as int),
                lastReviewedAt: Value(
                  remote['last_reviewed_at'] == null
                      ? null
                      : DateTime.parse(remote['last_reviewed_at'] as String)
                            .toUtc(),
                ),
              ),
            );
      }
      for (final review
          in (state['srsReviews'] as List).cast<Map<String, dynamic>>()) {
        final matches = await database
            .customSelect(
              'SELECT DISTINCT kind,local_id FROM content_links WHERE server=? AND study_item_id=?',
              variables: [
                Variable(account.session!.server.toString()),
                Variable(review['item_id'] as String),
              ],
            )
            .get();
        if (matches.length != 1) continue;
        final cardId =
            '${matches.single.read<String>('kind')}:${matches.single.read<String>('local_id')}';
        final card = await (database.select(
          database.srsCards,
        )..where((row) => row.id.equals(cardId))).getSingleOrNull();
        if (card == null) continue;
        await database
            .into(database.srsReviews)
            .insert(
              SrsReviewsCompanion.insert(
                id: review['id'] as String,
                cardId: cardId,
                rating: review['rating'] as String,
                previousRevision: review['expected_revision'] as int,
                reviewedAt: DateTime.parse(review['reviewed_at'] as String)
                    .toUtc(),
                nextReviewAt: DateTime.parse(review['next_due_at'] as String)
                    .toUtc(),
              ),
              onConflict: DoNothing(target: [database.srsReviews.id]),
            );
      }
    });
  }

  Future<void> keepDeviceSettings() async {
    final saved = await database
        .customSelect(
          "SELECT payload_json FROM learning_outbox WHERE kind='settings' AND status='conflict' ORDER BY sequence DESC LIMIT 1",
        )
        .getSingleOrNull();
    if (saved == null) return;
    final payload =
        jsonDecode(saved.read<String>('payload_json')) as Map<String, dynamic>;
    await database.transaction(() async {
      await database.customStatement(
        "UPDATE learning_outbox SET status='resolved' WHERE kind='settings' AND status='conflict'",
      );
      await LearningQueue(database).add(
        'settings',
        DateTime.now().toUtc().toIso8601String(),
        payload..['occurredAt'] = DateTime.now().toUtc().toIso8601String(),
      );
    });
  }
}
