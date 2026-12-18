import 'dart:async';

import 'package:flutter/widgets.dart';

import 'notification_gateway.dart';
import 'reminder_repository.dart';
import 'reminder_settings.dart';

class ReminderController extends ChangeNotifier with WidgetsBindingObserver {
  ReminderController({
    required this.repository,
    required this.notifications,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ReminderRepository repository;
  final NotificationGateway notifications;
  final DateTime Function() _clock;
  StreamSubscription<DateTime?>? _subscription;
  Future<void> _tail = Future.value();
  int _pending = 0;
  bool _disposed = false;
  bool _started = false;
  ReminderSettings? settings;
  DateTime? nextDate;
  bool permissionGranted = false;
  String? error;
  bool get busy => _pending > 0;

  Future<void> start() {
    if (_started) return _tail;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _subscription = repository.watchFirstDue().listen(
      (_) => unawaited(refresh()),
      onError: (Object _) {
        error = 'Не удалось обновить расписание. Повторите попытку.';
        _notify();
      },
    );
    return refresh();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) {
    if (_disposed) return Future.value();
    _pending++;
    _notify();
    _tail = _tail.then((_) async {
      if (_disposed) {
        _pending--;
        return;
      }
      error = null;
      try {
        await action();
      } catch (_) {
        error = 'Не удалось настроить напоминания. Повторите попытку.';
      } finally {
        _pending--;
        _notify();
      }
    });
    return _tail;
  }

  Future<void> _synchronize() async {
    settings = await repository.load();
    if (_disposed) return;
    nextDate = null;
    permissionGranted = await notifications.isAllowed();
    if (_disposed) return;
    await notifications.cancel();
    if (_disposed) return;
    if (!settings!.enabled || !permissionGranted) return;
    final date = nextReminderDate(
      now: _clock(),
      dueAt: await repository.firstDue(),
      settings: settings!,
    );
    if (_disposed) return;
    if (date != null) {
      await notifications.schedule(date);
      nextDate = date;
    }
  }

  Future<void> refresh() => _run(_synchronize);

  Future<void> configure(ReminderSettings value) => _run(() async {
    if (value.enabled && !await notifications.requestPermission()) {
      permissionGranted = false;
      error = 'Уведомления запрещены. Разрешите их в настройках Android и попробуйте снова.';
      return;
    }
    await repository.save(value);
    await _synchronize();
  });

  Future<void> showNow() => _run(() async {
    if (settings?.enabled != true) return;
    permissionGranted = await notifications.isAllowed();
    if (!permissionGranted) {
      error = 'Уведомления запрещены в настройках Android.';
      return;
    }
    await notifications.showNow();
  });

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refresh());
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  Future<void> shutdown() async {
    dispose();
    await _tail;
    await notifications.cancel();
  }
}
