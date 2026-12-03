import 'package:flutter/material.dart';

import '../srs/srs_date_format.dart';
import 'reminder_controller.dart';
import 'reminder_settings.dart';

class ReminderSettingsScreen extends StatelessWidget {
  const ReminderSettingsScreen({super.key, required this.controller});

  final ReminderController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Напоминания')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final settings = controller.settings;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Напомним о ближайшем повторении SRS в выбранное время. После занятия расписание обновится.',
                  ),
                  const SizedBox(height: 16),
                  if (controller.busy)
                    const LinearProgressIndicator(
                      semanticsLabel: 'Настройка напоминаний',
                    ),
                  if (settings != null) ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Напоминать о повторении'),
                      value: settings.enabled,
                      onChanged: controller.busy
                          ? null
                          : (enabled) => controller.configure(
                              ReminderSettings(
                                enabled: enabled,
                                hour: settings.hour,
                                minute: settings.minute,
                              ),
                            ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule),
                      title: const Text('Удобное время'),
                      subtitle: Text(
                        '${settings.hour.toString().padLeft(2, '0')}:${settings.minute.toString().padLeft(2, '0')}',
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      enabled: !controller.busy,
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: settings.hour,
                            minute: settings.minute,
                          ),
                          builder: (context, child) => MediaQuery(
                            data: MediaQuery.of(context)
                                .copyWith(alwaysUse24HourFormat: true),
                            child: child!,
                          ),
                          helpText: 'Время напоминания',
                          cancelText: 'Отмена',
                          confirmText: 'Сохранить',
                          hourLabelText: 'Часы',
                          minuteLabelText: 'Минуты',
                        );
                        if (time == null) return;
                        await controller.configure(
                          ReminderSettings(
                            enabled: settings.enabled,
                            hour: time.hour,
                            minute: time.minute,
                          ),
                        );
                      },
                    ),
                    if (settings.enabled && !controller.permissionGranted)
                      const Text(
                        'Показ уведомлений запрещён Android. Обучение остаётся доступным.',
                      ),
                    if (controller.nextDate case final date?)
                      Text('Ближайшее напоминание: ${formatSrsDate(date)}')
                    else if (settings.enabled &&
                        controller.permissionGranted &&
                        controller.error == null &&
                        !controller.busy)
                      const Text(
                        'Нет карточек для повторения. Добавьте слова или иероглифы в SRS — напоминание появится автоматически.',
                      ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed:
                          controller.busy ||
                              !controller.permissionGranted ||
                              !settings.enabled
                          ? null
                          : controller.showNow,
                      icon: const Icon(Icons.notifications_outlined),
                      label: const Text('Отправить уведомление сейчас'),
                    ),
                  ],
                  if (controller.error case final error?) ...[
                    const SizedBox(height: 16),
                    Text(error),
                    TextButton(
                      onPressed: controller.busy ? null : controller.refresh,
                      child: const Text('Повторить настройку'),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'Время указано по часам устройства. Android может доставить уведомление позже при энергосбережении. После изменения часового пояса откройте приложение для обновления расписания.',
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
