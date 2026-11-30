import 'package:flutter/foundation.dart';

import 'diagnostic_draft_repository.dart';
import 'diagnostic_repository.dart';
import 'diagnostic_session.dart';

class DiagnosticSessionController extends ChangeNotifier {
  DiagnosticSessionController({
    required this._session,
    required this._drafts,
    required this._repository,
  });

  DiagnosticSession _session;
  final DiagnosticDraftRepository _drafts;
  final DiagnosticRepository _repository;
  Future<void> _operations = Future.value();
  int _pending = 0;
  bool _disposed = false;
  bool saved = false;
  String? error;

  DiagnosticSession get session => _session;
  bool get busy => _pending > 0;

  Future<void> select(int option) => _change((copy) => copy.select(option));
  Future<void> previous() => _change((copy) => copy.previous());
  Future<void> advance({bool skip = false}) =>
      _change((copy) => copy.advance(skip: skip));
  Future<void> markHeard(String id) =>
      _change((copy) => copy.markHeard(id), queued: true);

  Future<void> _change(
    void Function(DiagnosticSession) change, {
    bool queued = false,
  }) {
    if (_session.isFinished || (busy && !queued)) return Future.value();
    return _run(() async {
      if (_session.isFinished) return;
      final copy = DiagnosticSession.fromJson(_session.toJson());
      change(copy);
      await _drafts.save(copy);
      _session = copy;
      if (copy.isFinished) await _saveResult();
    });
  }

  Future<void> retrySave() {
    if (busy || saved || !_session.isFinished) return Future.value();
    return _run(_saveResult);
  }

  Future<void> _saveResult() async {
    await _repository.save(_session.attempt!);
    await _drafts.remove(_session.id);
    saved = true;
  }

  Future<void> _run(Future<void> Function() operation) {
    _pending++;
    _notify();
    _operations = _operations.then((_) async {
      try {
        error = null;
        await operation();
      } on DiagnosticDraftConflict {
        error = 'Диагностика изменена на другом экране. Выйдите и продолжите сохранённую попытку.';
      } catch (_) {
        error = _session.isFinished
            ? 'Не удалось сохранить результат. Повторите сохранение.'
            : 'Не удалось сохранить изменения. Повторите действие.';
      } finally {
        _pending--;
        _notify();
      }
    });
    return _operations;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
