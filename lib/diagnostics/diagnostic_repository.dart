import 'dart:convert';

import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import 'diagnostic_attempt.dart';

abstract interface class DiagnosticRepository {
  Future<void> save(DiagnosticAttempt attempt);
  Stream<List<DiagnosticAttempt>> watchHistory({int limit = 20});
}

class LocalDiagnosticRepository implements DiagnosticRepository {
  LocalDiagnosticRepository(this._database);
  final AppDatabase _database;

  @override
  Future<void> save(DiagnosticAttempt attempt) async {
    await _database
        .into(_database.diagnosticAttempts)
        .insert(
          DiagnosticAttemptsCompanion.insert(
            id: attempt.id,
            completedAt: attempt.completedAt.toUtc(),
            contentVersion: attempt.contentVersion,
            rubricVersion: attempt.rubricVersion,
            recommendedLevel: attempt.recommendedLevel,
            correctCount: attempt.correct,
            questionCount: attempt.responses.length,
            responsesJson: jsonEncode(
              attempt.responses.map((response) => response.toJson()).toList(),
            ),
          ),
          onConflict: DoNothing(target: [_database.diagnosticAttempts.id]),
        );
  }

  @override
  Stream<List<DiagnosticAttempt>> watchHistory({int limit = 20}) {
    if (limit < 1) throw ArgumentError.value(limit, 'limit');
    final query = _database.select(_database.diagnosticAttempts)
      ..orderBy([
        (row) => OrderingTerm.desc(row.completedAt),
        (row) => OrderingTerm.desc(row.rowId),
      ])
      ..limit(limit);
    return query.watch().map(
      (rows) => rows.map((row) {
        final attempt = DiagnosticAttempt(
          id: row.id,
          completedAt: row.completedAt.toUtc(),
          contentVersion: row.contentVersion,
          rubricVersion: row.rubricVersion,
          recommendedLevel: row.recommendedLevel,
          responses: (jsonDecode(row.responsesJson) as List)
              .map(
                (json) =>
                    DiagnosticResponse.fromJson(json as Map<String, dynamic>),
              )
              .toList(),
        );
        if (attempt.correct != row.correctCount ||
            attempt.responses.length != row.questionCount) {
          throw const FormatException('Повреждён результат диагностики');
        }
        return attempt;
      }).toList(),
    );
  }
}
