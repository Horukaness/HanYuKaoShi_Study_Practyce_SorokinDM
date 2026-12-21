import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'account_session.dart';
import 'api_client.dart';
import 'session_storage.dart';

class AccountRepository extends ChangeNotifier {
  AccountRepository({ApiClient? client, SessionStorage? storage})
    : _client = client ?? ApiClient(),
      _storage = storage ?? const SecureSessionStorage();

  final ApiClient _client;
  final SessionStorage _storage;
  AccountSession? session;
  List<Map<String, dynamic>> _pendingLogout = [];
  Future<SessionTokens>? _refreshing;
  bool busy = false;
  bool _disposed = false;
  String? error;

  String get storageKey => session?.storageKey ?? 'hanyu';
  bool get requiresLogin =>
      session != null &&
      (session!.tokens == null ||
          !session!.tokens!.refreshExpiresAt.isAfter(DateTime.now().toUtc()));

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    final value = await _storage.read();
    if (value == null) return;
    final json = jsonDecode(value) as Map<String, dynamic>;
    final pending = (json['pendingLogout'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    for (final item in pending) {
      parseServerAddress(item['server'] as String);
      if (item['refreshToken'] is! String) {
        throw const FormatException('Неверный формат сохранённого сеанса');
      }
    }
    AccountSession? local;
    if (json['session'] case final Map<String, dynamic> saved) {
      final previous = AccountSession.fromJson(saved);
      final tokens = previous.tokens;
      final active =
          tokens != null &&
          tokens.refreshExpiresAt.isAfter(DateTime.now().toUtc()) &&
          !pending.any((item) => item['refreshToken'] == tokens.refreshToken);
      local = AccountSession(
        server: previous.server,
        profile: previous.profile,
        tokens: active ? tokens : null,
      );
    }
    await _save(local, pending);
  }

  Future<void> _save(
    AccountSession? next,
    List<Map<String, dynamic>> pending,
  ) async {
    await _storage.write(
      jsonEncode({'session': next?.toJson(), 'pendingLogout': pending}),
    );
    session = next;
    _pendingLogout = pending;
    _notify();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (busy) {
      throw const ApiException('Дождитесь завершения текущего запроса.');
    }
    busy = true;
    error = null;
    _notify();
    try {
      await action();
    } on ApiException catch (exception) {
      error = exception.message;
      rethrow;
    } catch (_) {
      error = 'Не удалось сохранить или прочитать данные учётной записи. Повторите попытку.';
      throw ApiException(error!);
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> register(
    Uri server,
    String email,
    String password,
    String name,
  ) => _run(() async {
    await _client.request(
      server,
      '/api/auth/register',
      method: 'POST',
      body: {
        'email': email.trim(),
        'password': password,
        'displayName': name.trim(),
      },
    );
  });

  Future<void> login(Uri server, String email, String password) =>
      _run(() async {
        await _flushLogouts();
        final json = await _client.request(
          server,
          '/api/auth/login',
          method: 'POST',
          body: {'email': email.trim(), 'password': password},
        );
        final tokens = SessionTokens.fromJson(json);
        try {
          final profile = AccountProfile.fromJson(
            await _client.request(
              server,
              '/api/profile',
              token: tokens.accessToken,
            ),
          );
          final previous = session;
          final pending = [..._pendingLogout];
          if (previous?.tokens case final old?) {
            pending.add({
              'server': previous!.server.toString(),
              'refreshToken': old.refreshToken,
            });
          }
          await _save(
            AccountSession(server: server, profile: profile, tokens: tokens),
            pending,
          );
        } catch (_) {
          try {
            await _client.request(
              server,
              '/api/auth/logout',
              method: 'POST',
              body: {'refreshToken': tokens.refreshToken},
            );
          } catch (_) {}
          rethrow;
        }
      });

  Future<SessionTokens> _renew() async {
    final current = session!;
    final tokens = current.tokens;
    if (tokens == null ||
        !tokens.refreshExpiresAt.isAfter(DateTime.now().toUtc())) {
      await _invalidate(current);
      throw const ApiException(
        'Сеанс завершён. Войдите повторно.',
        status: 401,
      );
    }
    try {
      final next = SessionTokens.fromJson(
        await _client.request(
          current.server,
          '/api/auth/refresh',
          method: 'POST',
          body: {'refreshToken': tokens.refreshToken},
        ),
      );
      await _save(
        AccountSession(
          server: current.server,
          profile: current.profile,
          tokens: next,
        ),
        _pendingLogout,
      );
      return next;
    } on ApiException catch (exception) {
      if (exception.status == 401) await _invalidate(current);
      rethrow;
    }
  }

  Future<SessionTokens> _refresh() async {
    final existing = _refreshing;
    if (existing != null) return existing;
    final future = _renew();
    _refreshing = future;
    try {
      return await future;
    } finally {
      _refreshing = null;
    }
  }

  Future<void> _invalidate(AccountSession current) => _save(
    AccountSession(
      server: current.server,
      profile: current.profile,
      tokens: null,
    ),
    _pendingLogout,
  );

  Future<void> refreshProfile() => _run(() async {
    await _flushLogouts();
    final current = session;
    if (current == null) return;
    var tokens = current.tokens;
    if (tokens == null ||
        !tokens.accessExpiresAt.isAfter(
          DateTime.now().toUtc().add(const Duration(seconds: 30)),
        )) {
      tokens = await _refresh();
    }
    Map<String, dynamic> profile;
    try {
      profile = await _client.request(
        current.server,
        '/api/profile',
        token: tokens.accessToken,
      );
    } on ApiException catch (exception) {
      if (exception.status != 401) rethrow;
      tokens = await _refresh();
      try {
        profile = await _client.request(
          current.server,
          '/api/profile',
          token: tokens.accessToken,
        );
      } on ApiException catch (retry) {
        if (retry.status == 401) await _invalidate(session!);
        rethrow;
      }
    }
    final loaded = AccountProfile.fromJson(profile);
    if (loaded.id != current.profile.id) {
      throw const ApiException('Данные учётной записи не совпадают.');
    }
    await _save(
      AccountSession(server: current.server, profile: loaded, tokens: tokens),
      _pendingLogout,
    );
  });

  Future<void> logout() => _run(() async {
    final current = session;
    final pending = [..._pendingLogout];
    if (current?.tokens case final tokens?) {
      pending.add({
        'server': current!.server.toString(),
        'refreshToken': tokens.refreshToken,
      });
    }
    await _save(null, pending);
    await _flushLogouts();
  });

  Future<Map<String, dynamic>> authorizedRequest(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
    int maxResponseBytes = 65536,
    String? storageKey,
  }) async {
    final current = session;
    if (current == null ||
        current.tokens == null ||
        (storageKey != null && current.storageKey != storageKey)) {
      throw const ApiException('Войдите в свою учётную запись.', status: 401);
    }
    var tokens = current.tokens!;
    if (!tokens.accessExpiresAt.isAfter(
      DateTime.now().toUtc().add(const Duration(seconds: 30)),
    )) {
      tokens = await _refresh();
    }
    Future<Map<String, dynamic>> send() async {
      if (session?.storageKey != current.storageKey) {
        throw const ApiException('Учётная запись изменилась.', status: 401);
      }
      final result = await _client.request(
        current.server,
        path,
        method: method,
        body: body,
        token: tokens.accessToken,
        maxResponseBytes: maxResponseBytes,
      );
      if (session?.storageKey != current.storageKey) {
        throw const ApiException('Учётная запись изменилась.', status: 401);
      }
      return result;
    }

    try {
      return await send();
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
      tokens = await _refresh();
      return send();
    }
  }

  Future<void> _flushLogouts() async {
    for (final item in [..._pendingLogout]) {
      try {
        await _client.request(
          parseServerAddress(item['server'] as String),
          '/api/auth/logout',
          method: 'POST',
          body: {'refreshToken': item['refreshToken']},
        );
      } on ApiException {
        continue;
      }
      await _save(session, [..._pendingLogout]..remove(item));
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _client.close();
    super.dispose();
  }
}
