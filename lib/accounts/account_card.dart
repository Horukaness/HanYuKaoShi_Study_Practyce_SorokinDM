import 'package:flutter/material.dart';

import 'account_scope.dart';
import 'account_screen.dart';
import 'api_client.dart';
import '../content/content_admin_screen.dart';

class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  Future<void> _perform(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on ApiException catch (exception) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(exception.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = AccountScope.of(context);
    final session = account.session;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session?.profile.displayName ?? 'Гостевой режим',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (session != null) ...[
              Text(session.profile.email),
              Text(
                session.profile.role == 'content_admin'
                    ? 'Администратор контента'
                    : 'Пользователь',
              ),
              Text(session.server.toString()),
              if (account.requiresLogin)
                const Text(
                  'Сеанс завершён. Локальные материалы доступны; для подключения войдите повторно.',
                ),
            ] else
              const Text(
                'Можно учиться без входа. Прогресс сохраняется на устройстве.',
              ),
            if (account.error != null)
              Text(
                account.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (account.busy) const LinearProgressIndicator(),
            Wrap(
              spacing: 8,
              children: [
                if (session?.profile.role == 'content_admin')
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const ContentAdminScreen(),
                      ),
                    ),
                    child: const Text('Управление материалами'),
                  ),
                if (session == null || account.requiresLogin)
                  FilledButton(
                    onPressed: account.busy
                        ? null
                        : () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => const AccountScreen(),
                            ),
                          ),
                    child: Text(
                      session == null ? 'Вход и регистрация' : 'Войти повторно',
                    ),
                  ),
                if (session != null) ...[
                  if (!account.requiresLogin)
                    TextButton(
                      onPressed: account.busy
                          ? null
                          : () => _perform(context, account.refreshProfile),
                      child: const Text('Обновить профиль'),
                    ),
                  TextButton(
                    onPressed: account.busy
                        ? null
                        : () => _perform(context, account.logout),
                    child: const Text('Выйти'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
