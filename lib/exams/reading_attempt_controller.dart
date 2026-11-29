import 'package:flutter/foundation.dart';

import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_repository.dart';
import 'reading_draft_repository.dart';
import 'reading_session.dart';
import 'hsk1_reading.dart';

class ReadingAttemptController extends ChangeNotifier {
  ReadingAttemptController({
    required this._session,
    required this._drafts,
    required this._results,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  ReadingSession _session;
  final ReadingDraftRepository _drafts;
  final ExerciseResultRepository _results;
  final DateTime Function() _now;
  bool _disposed = false;
  bool busy = false;
  bool saved = false;
  String? error;
  ExerciseResult? result;

  ReadingSession get session => _session;

  Future<void> select(String questionId, int option) => _update((copy) {
    copy.select(questionId, option, _now());
  });

  Future<void> moveTo(int index) => _update((copy) {
    RangeError.checkValidIndex(index, hsk1ReadingQuestions);
    copy.questionIndex = index;
  });

  Future<void> _update(void Function(ReadingSession) change) async {
    if (busy || _session.isFinished) return;
    if (_session.remaining(_now()) == Duration.zero) {
      await finish();
      return;
    }
    busy = true;
    error = null;
    _notify();
    try {
      final copy = ReadingSession.fromJson(_session.toJson());
      change(copy);
      await _drafts.save(copy);
      _session = copy;
    } catch (_) {
      error = 'Не удалось сохранить изменения. Повторите действие.';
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
      final copy = ReadingSession.fromJson(_session.toJson());
      final completed = copy.finish(_now());
      _session = copy;
      result = completed;
      _notify();
      await _drafts.save(copy);
      await _results.save(completed);
      await _drafts.remove(copy.id);
      saved = true;
    } catch (_) {
      error = 'Не удалось сохранить результат. Повторите сохранение.';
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
