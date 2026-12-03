import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as timezone;

abstract interface class NotificationGateway {
  Future<bool> isAllowed();
  Future<bool> requestPermission();
  Future<void> schedule(DateTime date);
  Future<void> cancel();
  Future<void> showNow();
}

class AndroidNotificationGateway implements NotificationGateway {
  AndroidNotificationGateway({required this.onTap});

  final VoidCallback onTap;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initializing;
  static const _reminderId = 4101;
  static const _previewId = 4102;
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'hanyu_srs',
      'Повторение слов и иероглифов',
      channelDescription: 'Напоминания о ближайшем повторении SRS',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: 'ic_stat_hanyu',
    ),
  );

  Future<void> _initialize() async {
    if (_initializing != null) return _initializing!;
    final future = _initializePlugin();
    _initializing = future;
    try {
      await future;
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  Future<void> _initializePlugin() async {
    final initialized = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_hanyu'),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == 'srs') onTap();
      },
    );
    if (initialized == false) throw StateError('Уведомления недоступны');
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true &&
        launch?.notificationResponse?.payload == 'srs') {
      onTap();
    }
  }

  AndroidFlutterLocalNotificationsPlugin get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()!;

  @override
  Future<bool> isAllowed() async {
    await _initialize();
    return await _android.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _initialize();
    return await _android.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> cancel() async {
    await _initialize();
    await _plugin.cancel(id: _reminderId);
    await _plugin.cancel(id: _previewId);
  }

  @override
  Future<void> schedule(DateTime date) async {
    await _initialize();
    await _plugin.zonedSchedule(
      id: _reminderId,
      title: 'Пора повторить китайские слова',
      body: 'В очереди SRS есть карточки для повторения. Откройте занятие.',
      scheduledDate: timezone.TZDateTime.from(date.toUtc(), timezone.UTC),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'srs',
    );
  }

  @override
  Future<void> showNow() async {
    await _initialize();
    await _plugin.show(
      id: _previewId,
      title: 'HanYuKaoShi · Напоминания',
      body: 'Уведомления включены. Нажмите, чтобы открыть повторение слов.',
      notificationDetails: _details,
      payload: 'srs',
    );
  }
}
