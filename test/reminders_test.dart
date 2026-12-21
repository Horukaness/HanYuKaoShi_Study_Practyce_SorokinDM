import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/storage/app_database.dart';
import 'package:flutter_application_1/reminders/notification_gateway.dart';
import 'package:flutter_application_1/reminders/reminder_controller.dart';
import 'package:flutter_application_1/reminders/reminder_settings.dart';
import 'package:flutter_application_1/reminders/reminder_repository.dart';

final now = DateTime(2026, 12, 21, 19);

class DueRepo extends LocalReminderRepository {
  DueRepo(super.db);
  @override
  Future<DateTime?> firstDue() async => now;
}

class Notices implements NotificationGateway {
  Notices(this.allowed);
  final bool allowed;
  DateTime? date;
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<bool> isAllowed() async => allowed;
  @override
  Future<void> schedule(DateTime value) async {
    date = value;
  }

  @override
  Future<void> cancel() async {
    date = null;
  }

  @override
  Future<void> showNow() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final allowed in [true, false]) {
    test(
      allowed ? 'N01 schedule and disable' : 'N02 permission denied',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final notices = Notices(allowed);
        final repo = DueRepo(db);
        final c = ReminderController(
          repository: repo,
          notifications: notices,
          clock: () => now,
        );
        addTearDown(c.shutdown);
        await c.configure(const ReminderSettings(enabled: true));
        expect((await repo.load()).enabled, allowed);
        expect(notices.date, allowed ? DateTime(2026, 12, 21, 20) : null);
        if (allowed) {
          expect(c.error, isNull);
          await c.configure(const ReminderSettings());
          expect(notices.date, isNull);
          expect((await repo.load()).enabled, isFalse);
        } else {
          expect(c.error, contains('запрещены'));
        }
      },
    );
  }
}
