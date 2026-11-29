import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/features/reminders/data/reminder_repository.dart';
import 'package:fitness_local_first/features/reminders/domain/reminder.dart';
import 'package:fitness_local_first/platform/reminders.dart';

final reminderRepositoryProvider = Provider(
  (ref) => ReminderRepository(ref.watch(databaseProvider)),
);
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => AndroidReminderScheduler(),
);
final remindersProvider = StreamProvider(
  (ref) => ref.watch(reminderRepositoryProvider).watch(),
);
final reminderAccessProvider = FutureProvider(
  (ref) => ref.watch(reminderSchedulerProvider).status(),
);
final reminderSyncProvider = NotifierProvider<ReminderSync, String?>(
  ReminderSync.new,
);

class ReminderSync extends Notifier<String?> {
  Future<void> pending = Future.value();
  @override
  String? build() {
    ref.listen(remindersProvider, (_, value) {
      if (value.hasValue) refresh();
    });
    Future.microtask(() {
      if (ref.mounted) refresh();
    });
    return null;
  }

  /// Read SQLite when executing, so an older queued update cannot undo a newer one.
  Future<void> refresh() {
    pending = pending
        .then((_) async {
          if (!ref.mounted) return;
          final rows = await ref.read(reminderRepositoryProvider).load();
          if (!ref.mounted) return;
          await ref.read(reminderSchedulerProvider).configure(rows);
          if (ref.mounted) state = null;
        })
        .catchError((Object error) {
          if (ref.mounted) state = 'No se pudieron programar los recordatorios. Reintenta desde Ajustes.';
        });
    return pending;
  }

  Future<void> save(
    DailyReminder reminder, {
    bool? enabled,
    int? minute,
  }) async {
    final active = enabled ?? reminder.enabled;
    final scheduler = ref.read(reminderSchedulerProvider);
    if (active && !(await scheduler.status()).allowed) {
      final allowed = await scheduler.requestPermission();
      ref.invalidate(reminderAccessProvider);
      if (!allowed) {
        throw const AppFailure(
          'Activa el permiso de notificaciones en los ajustes de Android para recibir recordatorios.',
        );
      }
    }
    await ref
        .read(reminderRepositoryProvider)
        .save(reminder.kind, active, minute ?? reminder.minuteOfDay);
    await refresh();
    if (state != null) throw AppFailure(state!);
    ref.invalidate(reminderAccessProvider);
  }
}
