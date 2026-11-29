import 'dart:convert';

import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import 'reading_session.dart';

abstract interface class ReadingDraftRepository {
  Future<ReadingSession?> load();
  Future<void> save(ReadingSession session);
  Future<void> remove(String attemptId);
}

class LocalReadingDraftRepository implements ReadingDraftRepository {
  LocalReadingDraftRepository(this._database);
  final AppDatabase _database;

  @override
  Future<ReadingSession?> load() async {
    final row = await _database
        .select(_database.readingDrafts)
        .getSingleOrNull();
    if (row == null) return null;
    final session = ReadingSession.fromJson(
      jsonDecode(row.sessionJson) as Map<String, dynamic>,
    );
    if (session.id != row.attemptId) {
      throw const FormatException('Неверный идентификатор попытки');
    }
    return session;
  }

  @override
  Future<void> save(ReadingSession session) async {
    final json = jsonEncode(ReadingSession.fromJson(session.toJson()).toJson());
    await _database
        .into(_database.readingDrafts)
        .insertOnConflictUpdate(
          ReadingDraftsCompanion.insert(
            slot: const Value(1),
            attemptId: session.id,
            sessionJson: json,
          ),
        );
  }

  @override
  Future<void> remove(String attemptId) async {
    await (_database.delete(
      _database.readingDrafts,
    )..where((row) => row.attemptId.equals(attemptId))).go();
  }
}
