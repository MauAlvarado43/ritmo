import 'package:drift/drift.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/features/reminders/domain/reminder.dart';

class ReminderRepository {
  ReminderRepository(this.db, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() now;

  List<DailyReminder> _merge(List<LocalReminder> rows) => [
    for (final kind in ReminderKind.values)
      DailyReminder(
        kind: kind,
        enabled:
            rows.where((r) => r.id == kind.id).firstOrNull?.enabled ?? false,
        minuteOfDay:
            rows.where((r) => r.id == kind.id).firstOrNull?.minuteOfDay ??
            kind.defaultMinute,
      ),
  ];

  Stream<List<DailyReminder>> watch() =>
      db.select(db.localReminders).watch().map(_merge);
  Future<List<DailyReminder>> load() async =>
      _merge(await db.select(db.localReminders).get());

  Future<void> save(ReminderKind kind, bool enabled, int minuteOfDay) async {
    if (minuteOfDay < 0 || minuteOfDay > 1439) {
      throw const AppFailure('La hora del recordatorio no es válida.');
    }
    await db
        .into(db.localReminders)
        .insertOnConflictUpdate(
          LocalRemindersCompanion.insert(
            id: kind.id,
            enabled: Value(enabled),
            minuteOfDay: minuteOfDay,
            updatedAtMs: now().millisecondsSinceEpoch,
          ),
        );
  }
}
