import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/accounts/account_repository.dart';
import 'package:flutter_application_1/accounts/session_storage.dart';

class MemorySession implements SessionStorage {
  MemorySession(this.value);
  String value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String data) async {
    value = data;
  }
}

void main() {
  for (final state in ['active', 'expired', 'logout']) {
    test('Session after restart: $state', () async {
      final now = DateTime.now().toUtc();
      final storage = MemorySession(
        jsonEncode({
          'session': {
            'server': 'https://localhost:7443',
            'profile': {
              'id': '12345678-0000-0000-0000-000000000001',
              'email': 'test@example.org',
              'displayName': 'Test',
              'role': 'user',
            },
            'tokens': {
              'accessToken': 'a' * 43,
              'refreshToken': 'b' * 64,
              'accessExpiresAt': now.toIso8601String(),
              'refreshExpiresAt': now
                  .add(Duration(days: state == 'expired' ? -1 : 1))
                  .toIso8601String(),
            },
          },
          'pendingLogout': [
            if (state == 'logout')
              {'server': 'https://localhost:7443', 'refreshToken': 'b' * 64},
          ],
        }),
      );
      final account = AccountRepository(storage: storage);
      addTearDown(account.dispose);
      await account.initialize();
      expect(account.session?.profile.displayName, 'Test');
      expect(account.requiresLogin, state != 'active');
      expect(account.session?.tokens != null, state == 'active');
    });
  }
}
