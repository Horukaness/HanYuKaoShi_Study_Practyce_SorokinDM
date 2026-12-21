import 'package:flutter/foundation.dart';

import 'exam_repository.dart';
import 'exam_session.dart';

class ExamAttemptController extends ChangeNotifier {
  ExamAttemptController(
    this._session,
    this._repository, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;
  ExamSession _session;
  final ExamRepository _repository;
  final DateTime Function() _now;
  bool busy = false;
  bool saved = false;
  bool _disposed = false;
  String? error;
  ExamSession get session => _session;

  Future<void> write(String id, String text) =>
      _update((s) => s.write(id, text, _now()));
  Future<void> select(String id, int option) =>
      _update((s) => s.select(id, option, _now()));
  Future<void> moveTo(int index) => _update((s) => s.moveTo(index, _now()));

  Future<void> _update(void Function(ExamSession) change) async {
    if (busy || saved || _session.isFinished) return;
    if (_session.remaining(_now()) == Duration.zero) return finish();
    busy = true;
    error = null;
    _notify();
    try {
      final copy = ExamSession.fromJson(_session.toJson());
      change(copy);
      await _repository.save(copy);
      _session = copy;
    } catch (_) {
      error = 'Изменение не сохранено. Повторите действие.';
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> finish() async {
    if (busy || saved) return;
    busy = true;
    error = null;
    _notify();
    try {
      final copy = ExamSession.fromJson(_session.toJson());
      copy.finish(_now());
      _session = copy;
      await _repository.save(copy);
      await _repository.complete(copy);
      saved = true;
    } catch (_) {
      error = 'Результат не сохранён. Повторите сохранение.';
    } finally {
      busy = false;
      _notify();
    }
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
