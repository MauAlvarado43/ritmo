import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/features/reminders/application/providers.dart';
import 'package:fitness_local_first/features/reminders/domain/reminder.dart';
import 'package:fitness_local_first/features/reminders/presentation/widgets/reminder_time_form.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/secondary_scaffold.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});
  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool busy = false;
  Future<void> action(Future<void> Function() call) async {
    if (busy) return;
    setState(() => busy = true);
    await runUiAction(context, call);
    if (mounted) setState(() => busy = false);
  }

  Future<void> time(DailyReminder reminder) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (_) => ReminderTimeForm(minuteOfDay: reminder.minuteOfDay),
    );
    if (picked != null && mounted) {
      await action(
        () => ref
            .read(reminderSyncProvider.notifier)
            .save(reminder, minute: picked),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final access = ref.watch(reminderAccessProvider);
    final issue = ref.watch(reminderSyncProvider);
    return SecondaryScaffold(
      title: 'Recordatorios',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Un pequeño empujón.',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          const Text(
            'Avisos diarios en este teléfono. Activa solo los que quieras; toca uno para abrir su apartado. Los cambios se guardan al momento.',
          ),
          const SizedBox(height: 12),
          const Text(
            'La hora usa tu zona local. Android puede retrasar los avisos por ahorro de batería.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 16),
          if (access.value case final a? when !a.allowed)
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_off_outlined),
                title: Text(
                  a.available
                      ? 'Notificaciones desactivadas'
                      : 'Disponible en Android',
                ),
                subtitle: const Text(
                  'Se solicitará permiso al activar tu primer recordatorio.',
                ),
                trailing: a.available
                    ? TextButton(
                        onPressed: busy
                            ? null
                            : () => action(
                                ref
                                    .read(reminderSchedulerProvider)
                                    .openSettings,
                              ),
                        child: const Text('Abrir ajustes'),
                      )
                    : null,
              ),
            ),
          if (issue != null)
            Card(
              child: ListTile(
                title: Text(issue),
                trailing: TextButton(
                  onPressed: busy
                      ? null
                      : () => action(
                          ref.read(reminderSyncProvider.notifier).refresh,
                        ),
                  child: const Text('Reintentar'),
                ),
              ),
            ),
          ref
              .watch(remindersProvider)
              .when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) =>
                    const Text('No se pudieron leer los recordatorios.'),
                data: (rows) => Column(
                  children: [
                    for (final reminder in rows)
                      Card(
                        child: Column(
                          children: [
                            SwitchListTile(
                              key: Key('reminder-${reminder.kind.id}'),
                              title: Text(reminder.kind.label),
                              subtitle: Text(
                                reminder.enabled ? 'Cada día' : 'Desactivado',
                              ),
                              value: reminder.enabled,
                              onChanged: busy || access.value?.available != true
                                  ? null
                                  : (value) => action(
                                      () => ref
                                          .read(reminderSyncProvider.notifier)
                                          .save(reminder, enabled: value),
                                    ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    key: Key(
                                      'reminder-time-${reminder.kind.id}',
                                    ),
                                    onPressed: busy
                                        ? null
                                        : () => time(reminder),
                                    icon: const Icon(Icons.schedule),
                                    label: Text(
                                      TimeOfDay(
                                        hour: reminder.minuteOfDay ~/ 60,
                                        minute: reminder.minuteOfDay % 60,
                                      ).format(context),
                                    ),
                                  ),
                                  if (reminder.enabled &&
                                      access.value?.allowed == true)
                                    TextButton.icon(
                                      key: Key(
                                        'test-reminder-${reminder.kind.id}',
                                      ),
                                      onPressed: busy
                                          ? null
                                          : () => action(
                                              () => ref
                                                  .read(
                                                    reminderSchedulerProvider,
                                                  )
                                                  .sendTest(reminder.kind),
                                            ),
                                      icon: const Icon(
                                        Icons.notifications_outlined,
                                      ),
                                      label: const Text('Probar aviso'),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
