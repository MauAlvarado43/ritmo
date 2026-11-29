import 'package:fitness_local_first/features/reminders/domain/reminder.dart';
import 'package:fitness_local_first/platform/reminders.dart';

class FakeReminderScheduler implements ReminderScheduler {
  bool allowed = true, grant = true, fail = false;
  int requests = 0, settingsOpened = 0;
  List<DailyReminder> configured = [];
  List<ReminderKind> tested = [];
  @override
  Future<ReminderAccess> status() async =>
      ReminderAccess(available: true, allowed: allowed);
  @override
  Future<bool> requestPermission() async {
    requests++;
    return allowed = grant;
  }

  @override
  Future<void> configure(List<DailyReminder> reminders) async {
    if (fail) throw StateError('scheduler unavailable');
    configured = List.of(reminders);
  }

  @override
  Future<void> openSettings() async {
    settingsOpened++;
  }

  @override
  Future<void> sendTest(ReminderKind kind) async {
    tested.add(kind);
  }
}
