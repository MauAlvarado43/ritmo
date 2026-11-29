import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/routines/application/providers.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/routines/presentation/start_routine.dart';
import 'package:fitness_local_first/features/routines/presentation/widgets/routine_form.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/data_badge.dart';
import 'package:fitness_local_first/ui/muscle_group_divider.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/ui/design.dart';

class RoutineDetailScreen extends ConsumerStatefulWidget {
  const RoutineDetailScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<RoutineDetailScreen> createState() =>
      _RoutineDetailScreenState();
}

class _RoutineDetailScreenState extends ConsumerState<RoutineDetailScreen> {
  bool busy = false;

  Future<void> start(TrainingRoutine routine) async {
    if (busy) return;
    setState(() => busy = true);
    await runUiAction(context, () async {
      final id = await startRoutine(
        context,
        ref,
        routine,
        ref.read(selectedDayProvider),
      );
      if (id != null && mounted) context.go('/workouts/$id');
    });
    if (mounted) setState(() => busy = false);
  }

  Future<void> edit(TrainingRoutine routine) => showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => RoutineForm(
      editing: routine,
      onSave: (name, exercises) => ref
          .read(routineRepositoryProvider)
          .save(name, exercises, id: routine.id),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(routinesProvider);
    final routine = state.value?.where((r) => r.id == widget.id).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de rutina'),
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/routines');
            }
          },
        ),
        actions: [
          if (routine != null) ...[
            IconButton(
              tooltip: 'Editar rutina',
              onPressed: busy ? null : () => edit(routine),
              icon: const Icon(Icons.edit_outlined),
            ),
            const SizedBox(width: 8),
            DeleteRecordButton(
              kind: 'rutina',
              name: routine.name,
              enabled: !busy,
              consequence: 'Se eliminará la plantilla. Los entrenamientos ya registrados se conservarán.',
              onDelete: () async {
                await ref.read(routineRepositoryProvider).remove(routine.id);
                if (context.mounted) {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/routines');
                  }
                }
              },
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) =>
                  const Center(child: Text('No se pudo leer la rutina.')),
              data: (_) => routine == null
                  ? const Center(child: Text('Esta rutina ya no existe.'))
                  : ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        Text(
                          routine.name,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          routine.focus,
                          style: const TextStyle(color: primary),
                        ),
                        const DateSelector(),
                        const SizedBox(height: 12),
                        const Text(
                          'Este es tu plan. Al entrenar puedes elegir el orden y ajustar cada serie.',
                          style: TextStyle(color: muted),
                        ),
                        const SizedBox(height: 20),
                        for (final (i, e) in routine.exercises.indexed) ...[
                          if (i == 0 ||
                              routine.exercises[i - 1].group != e.group)
                            MuscleGroupDivider(e.group),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.name,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      DataBadge('${e.sets} series'),
                                      DataBadge(
                                        '${e.reps} repeticiones',
                                        tone: BadgeTone.repetitions,
                                      ),
                                      DataBadge(
                                        '${formatLb(e.milliLb)} lb',
                                        tone: BadgeTone.pounds,
                                      ),
                                      DataBadge(
                                        '≈ ${formatKg(milliLbToGrams(e.milliLb))} kg',
                                        tone: BadgeTone.kilograms,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: routine == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: FilledButton.icon(
                  key: Key('start-routine-${routine.id}'),
                  onPressed: busy ? null : () => start(routine),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Entrenar con esta rutina'),
                ),
              ),
            ),
    );
  }
}
