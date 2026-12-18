import 'package:flutter/material.dart';

import 'progress_sync.dart';

class ProgressSyncScreen extends StatelessWidget {
  const ProgressSyncScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final sync = ProgressSyncScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Синхронизация прогресса')),
      body: ListenableBuilder(
        listenable: sync,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (sync.busy) const LinearProgressIndicator(),
            if (sync.conflicts > 0) ...[
              Text(
                'Обнаружены изменения с другого устройства: ${sync.conflicts}. Актуальные настройки и даты повторения получены с сервера. История ответов сохранена.',
              ),
              TextButton(
                onPressed: sync.busy ? null : sync.keepDeviceSettings,
                child: const Text('Применить настройки этого устройства'),
              ),
            ],
            ListTile(
              title: const Text('Отправлено'),
              trailing: Text('${sync.sent}'),
            ),
            ListTile(
              title: const Text('Ожидает отправки'),
              trailing: Text('${sync.waiting}'),
            ),
            if (sync.localOnly > 0)
              Text(
                '${sync.localOnly} результатов сохранены только на устройстве: соответствующие материалы ещё не доступны на сервере.',
              ),
            if (sync.error case final error?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(error),
              ),
            FilledButton.icon(
              onPressed: sync.busy ? null : sync.synchronize,
              icon: const Icon(Icons.sync),
              label: const Text('Синхронизировать'),
            ),
          ],
        ),
      ),
    );
  }
}
