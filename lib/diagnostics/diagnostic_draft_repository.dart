import 'dart:convert';

import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import 'diagnostic_session.dart';

abstract interface class DiagnosticDraftRepository {
  Future<DiagnosticSession?> load();
  Future<void> save(DiagnosticSession session);
  Future<void> remove(String attemptId);
}

class DiagnosticDraftConflict implements Exception {
  const DiagnosticDraftConflict();
}

class LocalDiagnosticDraftRepository implements DiagnosticDraftRepository {
  LocalDiagnosticDraftRepository(this._database);
  final AppDatabase _database;

  @override
  Future<DiagnosticSession?> load() async {
    final row = await _database
        .select(_database.diagnosticDrafts)
        .getSingleOrNull();
    if (row == null) return null;
    final session = DiagnosticSession.fromJson(
      jsonDecode(row.sessionJson) as Map<String, dynamic>,
    );
    if (session.id != row.attemptId) {
      throw const FormatException('Неверный идентификатор диагностики');
    }
    return session;
  }

  @override
  Future<void> save(DiagnosticSession session) async {
    final expectedRevision = session.revision;
    final snapshot = DiagnosticSession.fromJson(session.toJson()).toJson()
      ..['revision'] = expectedRevision + 1;
    await _database.transaction(() async {
      final current = await _database
          .select(_database.diagnosticDrafts)
          .getSingleOrNull();
      if (current == null
          ? expectedRevision != 0
          : current.attemptId != session.id ||
                (jsonDecode(current.sessionJson)
                        as Map<String, dynamic>)['revision'] !=
                    expectedRevision) {
        throw const DiagnosticDraftConflict();
      }
      await _database
          .into(_database.diagnosticDrafts)
          .insertOnConflictUpdate(
            DiagnosticDraftsCompanion.insert(
              slot: const Value(1),
              attemptId: session.id,
              sessionJson: jsonEncode(snapshot),
            ),
          );
    });
    session.revision = expectedRevision + 1;
  }

  @override
  Future<void> remove(String attemptId) async {
    await (_database.delete(
      _database.diagnosticDrafts,
    )..where((row) => row.attemptId.equals(attemptId))).go();
  }
}
