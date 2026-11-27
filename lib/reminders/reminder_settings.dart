class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.hour = 20,
    this.minute = 0,
  });

  final bool enabled;
  final int hour;
  final int minute;
}

DateTime? nextReminderDate({
  required DateTime now,
  required DateTime? dueAt,
  required ReminderSettings settings,
}) {
  if (!settings.enabled || dueAt == null) return null;
  if (settings.hour < 0 ||
      settings.hour > 23 ||
      settings.minute < 0 ||
      settings.minute > 59) {
    throw ArgumentError('Неверное время напоминания');
  }
  final localNow = now.toLocal();
  final due = dueAt.toLocal();
  final start = due.isAfter(localNow) ? due : localNow;
  var candidate = DateTime(
    start.year,
    start.month,
    start.day,
    settings.hour,
    settings.minute,
  );
  if (!candidate.isAfter(localNow) || candidate.isBefore(due)) {
    candidate = DateTime(
      start.year,
      start.month,
      start.day + 1,
      settings.hour,
      settings.minute,
    );
  }
  return candidate;
}
