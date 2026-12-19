import 'dart:async';

import 'package:drift/drift.dart';

import '../accounts/account_repository.dart';
import '../storage/app_database.dart';
import 'progress_sync.dart';

class AutomaticSync {
  AutomaticSync(
    this.database,
    this.account,
    this.sync, {
    this.interval = const Duration(minutes: 1),
    this.retryDelay = const Duration(seconds: 5),
    this.maximumRetryDelay = const Duration(minutes: 1),
    this.changeDelay = const Duration(seconds: 2),
  });
  final AppDatabase database;
  final AccountRepository account;
  final ProgressSync sync;
  final Duration interval, retryDelay, maximumRetryDelay, changeDelay;
  Timer? _timer;
  StreamSubscription<Set<TableUpdate>>? _updates;
  Future<void>? _running;
  bool _active = false,
      _disposed = false,
      _inspecting = false,
      _blocked = false;
  int _failures = 0;
  (int, int)? _lastQueued;

  bool get _allowed =>
      !_disposed &&
      _active &&
      account.storageKey == sync.storageKey &&
      account.session?.tokens != null;
  void start() {
    if (_disposed) return;
    _updates ??= database.tableUpdates().listen(
      (_) => unawaited(_queueChanged()),
      onError: (Object _) {},
    );
    account.removeListener(_accountChanged);
    account.addListener(_accountChanged);
    resume();
  }

  void _accountChanged() {
    if (!_allowed) {
      _timer?.cancel();
      return;
    }
    if (_running == null && !account.busy && _timer == null) {
      _schedule(Duration.zero);
    }
  }

  void resume() {
    _active = true;
    _blocked = false;
    _failures = 0;
    _schedule(Duration.zero);
  }

  void pause() {
    _active = false;
    _timer?.cancel();
    _timer = null;
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    _timer = null;
    if (!_allowed || _blocked) return;
    _timer = Timer(delay, () {
      _timer = null;
      _running ??= _run().whenComplete(() => _running = null);
    });
  }

  Future<(int, int)> _signature() async {
    final row = await database.customSelect(
      '''SELECT
      (SELECT coalesce(max(sequence),0) FROM progress_outbox WHERE acknowledged_at IS NULL) AS results,
      (SELECT coalesce(max(sequence),0) FROM learning_outbox WHERE status='pending') AS learning''',
    ).getSingle();
    return (row.read<int>('results'), row.read<int>('learning'));
  }

  Future<void> _queueChanged() async {
    if (!_allowed || _running != null || _inspecting) return;
    _inspecting = true;
    try {
      final signature = await _signature();
      if (signature != _lastQueued && signature != (0, 0)) {
        _lastQueued = signature;
        _blocked = false;
        _failures = 0;
        _schedule(changeDelay);
      }
    } catch (_) {
    } finally {
      _inspecting = false;
    }
  }

  Future<void> _run() async {
    if (!_allowed) return;
    if (account.busy) {
      _schedule(changeDelay);
      return;
    }
    var delay = interval;
    try {
      final before = await _signature();
      await sync.synchronize();
      _lastQueued = await _signature();
      if (sync.error == null) {
        _failures = 0;
        if (_lastQueued != before && _lastQueued != (0, 0)) delay = changeDelay;
      } else if (sync.errorStatus == 401 ||
          sync.errorStatus == 409 ||
          sync.errorStatus == 422) {
        _blocked = true;
      } else {
        final multiplier = 1 << (_failures < 6 ? _failures : 6);
        _failures++;
        final milliseconds = retryDelay.inMilliseconds * multiplier;
        delay = Duration(
          milliseconds: milliseconds > maximumRetryDelay.inMilliseconds
              ? maximumRetryDelay.inMilliseconds
              : milliseconds,
        );
      }
    } catch (_) {
      delay = maximumRetryDelay;
    } finally {
      _schedule(delay);
    }
  }

  Future<void> shutdown() async {
    _disposed = true;
    pause();
    account.removeListener(_accountChanged);
    await _updates?.cancel();
    await _running;
  }
}
