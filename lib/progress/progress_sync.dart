import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';

import '../accounts/account_repository.dart';
import '../accounts/api_client.dart';
import '../storage/app_database.dart';
import 'progress_queue.dart';
import 'result_encoder.dart';
import 'learning_sync.dart';

class ProgressSync extends ChangeNotifier {
  ProgressSync(this.database, this.account, this.storageKey);
  final AppDatabase database;
  final AccountRepository account;
  final String storageKey;
  bool busy = false;
  bool _disposed = false;
  Future<void>? _running;
  String? error;
  int? errorStatus;
  int sent = 0, waiting = 0, localOnly = 0;
  int conflicts = 0;
  Future<void> Function()? onLearningChanged;
  Future<void> Function()? onRestore;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> synchronize() =>
      _running ??= _synchronize().whenComplete(() => _running = null);
  Future<void> _synchronize() async {
    if (_disposed) return;
    busy = true;
    error = null;
    errorStatus = null;
    sent = 0;
    localOnly = 0;
    _notify();
    try {
      final queue = ProgressQueue(database);
      final events = await queue.pending(limit: 1000);
      waiting = events.length;
      if (account.session?.tokens == null || account.storageKey != storageKey) {
        error = 'Для синхронизации войдите в учётную запись.';
        return;
      }
      for (final event in events) {
        if (_disposed || account.storageKey != storageKey) return;
        if (event.server != account.session!.server.toString()) {
          localOnly++;
          continue;
        }
        final saved = await database
            .customSelect(
              'SELECT request_json FROM progress_delivery WHERE event_id=?',
              variables: [Variable(event.id)],
            )
            .getSingleOrNull();
        final body = saved == null
            ? await ResultEncoder(database).encode(event)
            : jsonDecode(saved.read<String>('request_json'))
                  as Map<String, dynamic>;
        if (body == null) {
          localOnly++;
          continue;
        }
        await database.customStatement(
          'INSERT OR IGNORE INTO progress_delivery(event_id,request_json) VALUES(?,?)',
          [event.id, jsonEncode(body)],
        );
        final response = await account.authorizedRequest(
          '/api/progress/results',
          method: 'POST',
          body: body,
          storageKey: storageKey,
        );
        if (response['confirmed'] != true ||
            response['eventId'] != event.id ||
            response['sourceId'] != event.sourceId) {
          throw const ApiException(
            'Сервер не подтвердил сохранение результата.',
          );
        }
        await database.customStatement(
          'UPDATE progress_outbox SET acknowledged_at=? WHERE event_id=? AND profile_key=?',
          [DateTime.now().toUtc().toIso8601String(), event.id, storageKey],
        );
        sent++;
        waiting--;
        _notify();
      }
      final learning = LearningSync(database, account, storageKey);
      await learning.synchronize();
      await onRestore?.call();
      if (onRestore != null) await learning.receive();
      conflicts = learning.conflicts;
      await onLearningChanged?.call();
    } on ApiException catch (e) {
      error = e.message;
      errorStatus = e.status;
    } catch (_) {
      error = 'Не удалось синхронизировать результаты. Повторите попытку.';
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> shutdown() async {
    _disposed = true;
    await _running;
    super.dispose();
  }

  Future<void> keepDeviceSettings() async {
    if (busy) return;
    await LearningSync(database, account, storageKey).keepDeviceSettings();
    await synchronize();
  }
}

class ProgressSyncScope extends InheritedWidget {
  const ProgressSyncScope({
    super.key,
    required this.sync,
    required super.child,
  });
  final ProgressSync sync;
  static ProgressSync of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProgressSyncScope>()!.sync;
  @override
  bool updateShouldNotify(ProgressSyncScope oldWidget) =>
      sync != oldWidget.sync;
}
