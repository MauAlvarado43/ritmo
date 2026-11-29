import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/wear/data/wear_control_repository.dart';
import 'package:fitness_local_first/features/wear/application/wear_sync.dart';
import 'package:fitness_local_first/ui/live_timer.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/features/pulse/presentation/pulse_card.dart';
import 'package:fitness_local_first/features/running/application/providers.dart';
import 'package:fitness_local_first/features/running/application/run_tracker.dart';
import 'package:fitness_local_first/features/running/presentation/widgets/manual_run_dialog.dart';
import 'package:fitness_local_first/features/running/presentation/widgets/run_controls.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';

class RunningScreen extends ConsumerWidget {
  const RunningScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(runTrackerProvider);
    final receipts = ref.watch(wearReceiptsProvider).asData?.value ?? [];
    final remoteIds = receipts
        .where((r) => r.state == 'applied' && r.kind == 'run')
        .map((r) => r.id)
        .toSet();
    final remote = ref
        .watch(runsProvider)
        .asData
        ?.value
        .where((r) => r.status != 'completed' && remoteIds.contains(r.id))
        .firstOrNull;
    final run = state.run;
    final date = dateKey(ref.watch(selectedDayProvider));
    final runs = ref.watch(runsProvider);
    return AppFrame(
      index: 1,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'SAL Y ENCUENTRA TU RITMO',
            style: TextStyle(
              color: secondary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Un paso\na la vez.',
            style: Theme.of(context).textTheme.displaySmall
                ?.copyWith(fontWeight: FontWeight.w800, height: 1.1),
          ),
          const SizedBox(height: 24),
          if (remote != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('Carrera en el reloj'),
                    LiveTimer(
                      elapsedMs: remote.elapsedMs,
                      startedAtMs: remote.timerStartedAtMs,
                      large: true,
                    ),
                    Text('${kmLabel(remote.distanceMm)} km'),
                    PulseCard(
                      activityId: remote.id,
                      kind: 'run',
                      active: remote.status == 'running',
                    ),
                    FilledButton(
                      onPressed: () => runUiAction(
                        context,
                        () =>
                            WearControlRepository(ref.read(databaseProvider))
                                .requestPhone(remote.id),
                      ),
                      child: const Text('Continuar desde el celular'),
                    ),
                    const Text(
                      'Espera la conexión y la confirmación del reloj.',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            )
          else
            RunControls(
              state: state,
              onPlayPause: () => runUiAction(
                context,
                run?.status == 'running'
                    ? ref.read(runTrackerProvider.notifier).pause
                    : ref.read(runTrackerProvider.notifier).play,
              ),
              onFinish: () => runUiAction(context, () async {
                await ref.read(runTrackerProvider.notifier).finish();
                if (context.mounted) context.go('/');
              }),
            ),
          if (run != null)
            Align(
              alignment: Alignment.centerRight,
              child: DeleteRecordButton(
                key: Key('delete-run-${run.id}'),
                kind: 'carrera',
                name: 'Carrera en curso · ${dayLabel(run.performedOn)}',
                consequence: 'Se detendrán el GPS y el cronómetro y se eliminará esta carrera del historial y de las estadísticas.',
                enabled: !state.busy,
                onDelete: () =>
                    ref.read(runTrackerProvider.notifier).remove(run.id),
              ),
            ),
          if (run != null)
            PulseCard(
              activityId: run.id,
              kind: 'run',
              active: run.status == 'running',
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('manual-run'),
            onPressed: () => showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (_) => ManualRunDialog(
                day: ref.read(selectedDayProvider),
                onSave: (day, time, distance) async {
                  await ref
                      .read(runningRepositoryProvider)
                      .manualRun(day, time, distance);
                },
              ),
            ),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Registrar carrera manual'),
          ),
          const DateSelector(),
          const SectionTitle('Terminadas'),
          runs.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) =>
                const Text('No se pudo leer el historial de carreras.'),
            data: (rows) {
              final visible = rows
                  .where(
                    (r) => r.performedOn == date && r.status == 'completed',
                  )
                  .toList();
              return Column(
                children: [
                  if (visible.isEmpty)
                    const EmptyCard(
                      'Tu recorrido empieza aquí.',
                      'Guarda tiempo y distancia. También puedes registrar lo que marcó la caminadora.',
                      icon: Icons.directions_run,
                    ),
                  for (final r in visible)
                    Card(
                      child: ExpansionTile(
                        leading: const Icon(
                          Icons.directions_run,
                          color: secondary,
                        ),
                        title: Text(
                          '${r.distanceMm == 0 ? 'Distancia sin registrar' : '${kmLabel(r.distanceMm)} km'} · ${durationLabel(r.elapsedMs)}',
                        ),
                        onExpansionChanged: (open) {
                          if (open) context.push('/runs/${r.id}');
                        },
                        subtitle: Text(
                          '${r.source == 'gps' ? 'GPS · aproximación' : 'Registro manual'} · ${paceLabel(r.elapsedMs, r.distanceMm)}',
                        ),
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: DeleteRecordButton(
                              key: Key('delete-run-${r.id}'),
                              kind: 'carrera',
                              name:
                                  '${dayLabel(r.performedOn)} · ${kmLabel(r.distanceMm)} km · ${durationLabel(r.elapsedMs)}',
                              onDelete: () => ref
                                  .read(runTrackerProvider.notifier)
                                  .remove(r.id),
                            ),
                          ),
                          PulseCard(activityId: r.id, kind: 'run'),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}
