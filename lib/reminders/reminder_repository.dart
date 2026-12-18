import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import '../progress/learning_queue.dart';
import 'reminder_settings.dart';

abstract interface class ReminderRepository {
  Future<ReminderSettings> load();
  Future<void> save(ReminderSettings settings);
  Future<DateTime?> firstDue();
  Stream<DateTime?> watchFirstDue();
}

class LocalReminderRepository implements ReminderRepository {
  LocalReminderRepository(this._database);
  final AppDatabase _database;

  @override
  Future<ReminderSettings> load() async {
    final row = await _database
        .select(_database.reminderPreferences)
        .getSingleOrNull();
    return row == null
        ? const ReminderSettings()
        : ReminderSettings(
            enabled: row.enabled,
            hour: row.hour,
            minute: row.minute,
          );
  }

  @override
  Future<void> save(ReminderSettings settings) async {
    await _database.transaction(() async {
      await _database
          .into(_database.reminderPreferences)
          .insertOnConflictUpdate(
            ReminderPreferencesCompanion.insert(
              id: const Value(1),
              enabled: Value(settings.enabled),
              hour: Value(settings.hour),
              minute: Value(settings.minute),
            ),
          );
      await LearningQueue(_database).settings();
    });
  }

  SimpleSelectStatement<SrsCards, SrsCardRow> _firstQuery() =>
      _database.select(_database.srsCards)
        ..orderBy([(card) => OrderingTerm.asc(card.dueAt)])
        ..limit(1);

  @override
  Future<DateTime?> firstDue() async =>
      (await _firstQuery().getSingleOrNull())?.dueAt.toUtc();

  @override
  Stream<DateTime?> watchFirstDue() => _firstQuery()
      .watchSingleOrNull()
      .map((row) => row?.dueAt.toUtc())
      .distinct();
}
