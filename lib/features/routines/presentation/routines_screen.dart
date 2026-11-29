import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/routines/application/providers.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/routines/presentation/widgets/routine_form.dart';
import 'package:fitness_local_first/features/routines/presentation/start_routine.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';

class RoutinesScreen extends ConsumerStatefulWidget {
  const RoutinesScreen({super.key});
  @override
  ConsumerState<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends ConsumerState<RoutinesScreen> {
  bool busy = false;
  Future<void> form([TrainingRoutine? r]) => showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => RoutineForm(
      editing: r,
      onSave: (name, es) async {
        await ref.read(routineRepositoryProvider).save(name, es, id: r?.id);
      },
    ),
  );
  Future<void> start(TrainingRoutine r) async {
    if (busy) return;
    setState(() => busy = true);
    await runUiAction(context, () async {
      final id = await startRoutine(
        context,
        ref,
        r,
        ref.read(selectedDayProvider),
      );
      if (id != null && mounted) context.go('/workouts/$id');
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => AppFrame(
    index: 1,
    title: 'Mis rutinas',
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Prepáralo una vez.',
          style: Theme.of(context).textTheme.headlineLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        const Text(
          'Elige tu rutina y empieza. Puedes alternar los ejercicios según el equipo disponible.',
          style: TextStyle(color: muted),
        ),
        const DateSelector(),
        FilledButton.icon(
          key: const Key('create-routine'),
          onPressed: busy ? null : form,
          icon: const Icon(Icons.add),
          label: const Text('Crear rutina'),
        ),
        const SizedBox(height: 18),
        ref
            .watch(routinesProvider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('No se pudieron leer las rutinas.'),
              data: (rows) => Column(
                children: [
                  if (rows.isEmpty)
                    const EmptyCard(
                      'Tu plan de entrenamiento.',
                      'Agrega ejercicios, series, repeticiones y carga inicial en lb.',
                      icon: Icons.fitness_center,
                    ),
                  for (final r in rows)
                    Card(
                      key: ValueKey(r.id),
                      child: InkWell(
                        key: Key('routine-detail-${r.id}'),
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => context.push('/routines/${r.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 24,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    tooltip: 'Editar rutina',
                                    onPressed: busy ? null : () => form(r),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  const SizedBox(width: 8),
                                  DeleteRecordButton(
                                    kind: 'rutina',
                                    name: r.name,
                                    consequence: 'Se eliminará la plantilla. Los entrenamientos ya registrados se conservarán.',
                                    enabled: !busy,
                                    onDelete: () => ref
                                        .read(routineRepositoryProvider)
                                        .remove(r.id),
                                  ),
                                ],
                              ),
                              Text(
                                r.focus,
                                style: const TextStyle(color: primary),
                              ),
                              const SizedBox(height: 12),
                              for (final e in r.exercises)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    '${e.name} · ${e.sets} × ${e.reps} · ${formatLb(e.milliLb)} lb',
                                  ),
                                ),
                              const SizedBox(height: 8),
                              FilledButton.icon(
                                key: Key('start-routine-${r.id}'),
                                onPressed: busy ? null : () => start(r),
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Entrenar con esta rutina'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
      ],
    ),
  );
}
