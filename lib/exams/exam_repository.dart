import '../lessons/exercise_result.dart';

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';

import '../lessons/exercise_result_repository.dart';
import '../storage/app_database.dart';
import 'exam_session.dart';

abstract interface class ExamRepository {
  Future<ExamSession?> draft(String paperId);
  Future<ExamSession?> load(String attemptId);
  Future<void> save(ExamSession session);
  Future<void> complete(ExamSession session);
  Future<void> discard(String attemptId);
  Future<void> discardDraft(String paperId);
  Stream<List<ExerciseResult>> history(String paperId);
}

class LocalExamRepository implements ExamRepository {
  LocalExamRepository(this._database, this._results);
  final AppDatabase _database;
  final ExerciseResultRepository _results;

  ExamSession _read(ExamAttemptRow row) {
    final value = ExamSession.fromJson(
      jsonDecode(row.sessionJson) as Map<String, dynamic>,
    );
    if (value.id != row.id ||
        value.paper.id != row.paperId ||
        value.paper.version != row.contentVersion ||
        (row.status == 'completed' && !value.isFinished)) {
      throw const FormatException('Повреждена сохранённая попытка');
    }
    return value;
  }

  @override
  Future<ExamSession?> draft(String paperId) async {
    final row =
        await (_database.select(_database.examAttempts)..where(
              (r) => r.paperId.equals(paperId) & r.status.equals('draft'),
            ))
            .getSingleOrNull();
    return row == null ? null : _read(row);
  }

  @override
  Future<ExamSession?> load(String attemptId) async {
    final row = await (_database.select(
      _database.examAttempts,
    )..where((r) => r.id.equals(attemptId))).getSingleOrNull();
    return row == null ? null : _read(row);
  }

  @override
  Future<void> save(ExamSession session) => _database.transaction(() async {
    final validated = ExamSession.fromJson(session.toJson());
    final previous = await (_database.select(
      _database.examAttempts,
    )..where((r) => r.id.equals(session.id))).getSingleOrNull();
    if (previous != null &&
        (jsonEncode(_read(previous).paper.toJson()) !=
                jsonEncode(validated.paper.toJson()) ||
            _read(previous).startedAt != validated.startedAt)) {
      throw StateError('Контекст попытки изменять нельзя');
    }
    if (previous != null && previous.status == 'completed') {
      if (jsonEncode(_read(previous).toJson()) ==
          jsonEncode(validated.toJson())) {
        return;
      }
      throw StateError('Завершённую попытку изменять нельзя');
    }
    await _database
        .into(_database.examAttempts)
        .insertOnConflictUpdate(
          ExamAttemptsCompanion.insert(
            id: session.id,
            paperId: session.paper.id,
            contentVersion: session.paper.version,
            status: 'draft',
            sessionJson: jsonEncode(validated.toJson()),
          ),
        );
  });

  @override
  Future<void> complete(ExamSession session) => _database.transaction(() async {
    final validated = ExamSession.fromJson(session.toJson());
    if (!validated.isFinished) throw StateError('Нет результата экзамена');
    final previous = await (_database.select(
      _database.examAttempts,
    )..where((r) => r.id.equals(session.id))).getSingleOrNull();
    if (previous != null &&
        (jsonEncode(_read(previous).paper.toJson()) !=
                jsonEncode(validated.paper.toJson()) ||
            _read(previous).startedAt != validated.startedAt)) {
      throw StateError('Контекст попытки изменять нельзя');
    }
    if (previous != null && previous.status == 'completed') {
      if (jsonEncode(_read(previous).toJson()) !=
          jsonEncode(validated.toJson())) {
        throw StateError('Идентификатор попытки уже использован');
      }
      return;
    }
    await _results.save(validated.result);
    await _database
        .into(_database.examAttempts)
        .insertOnConflictUpdate(
          ExamAttemptsCompanion.insert(
            id: session.id,
            paperId: session.paper.id,
            contentVersion: session.paper.version,
            status: 'completed',
            sessionJson: jsonEncode(validated.toJson()),
          ),
        );
  });

  @override
  Stream<List<ExerciseResult>> history(String paperId) =>
      _results.watchForLesson(paperId);

  @override
  Future<void> discardDraft(String paperId) async {
    await (_database.delete(
      _database.examAttempts,
    )..where((r) => r.paperId.equals(paperId) & r.status.equals('draft'))).go();
  }

  @override
  Future<void> discard(String attemptId) async {
    await (_database.delete(
      _database.examAttempts,
    )..where((r) => r.id.equals(attemptId) & r.status.equals('draft'))).go();
  }
}

class ExamStoreScope extends InheritedWidget {
  const ExamStoreScope({
    super.key,
    required this.repository,
    required super.child,
  });
  final ExamRepository repository;
  static ExamRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExamStoreScope>()!.repository;
  @override
  bool updateShouldNotify(ExamStoreScope oldWidget) =>
      repository != oldWidget.repository;
}
