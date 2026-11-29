import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/routines/application/providers.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/routines/presentation/widgets/routine_form.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/form_page.dart';

Future<TrainingRoutine?> pickRoutine(BuildContext context, DateTime day) =>
    showDialog<TrainingRoutine>(
      context: context,
      builder: (_) => RoutinePicker(day: day),
    );

class RoutinePicker extends ConsumerStatefulWidget {
  const RoutinePicker({super.key, required this.day});
  final DateTime day;
  @override
  ConsumerState<RoutinePicker> createState() => _RoutinePickerState();
}

class _RoutinePickerState extends ConsumerState<RoutinePicker> {
  bool busy = false;

  Future<void> create() async {
    setState(() => busy = true);
    TrainingRoutine? routine;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RoutineForm(
        onSave: (name, exercises) async {
          final repository = ref.read(routineRepositoryProvider);
          final id = await repository.save(name, exercises);
          routine = await repository.get(id);
        },
      ),
    );
    if (!mounted) return;
    if (saved == true && routine != null) {
      Navigator.pop(context, routine);
    } else {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: FormPage(
      title: const Text('Elegir rutina'),
      content: ListView(
        children: [
          Text(
            'Entrenamiento del ${dayLabel(dateKey(widget.day))}',
            style: const TextStyle(color: primary),
          ),
          const SizedBox(height: 12),
          const Text(
            'Los ejercicios y sus valores se copiarán a una nueva sesión. Podrás hacerlos en el orden que quieras.',
          ),
          const SizedBox(height: 20),
          ref
              .watch(routinesProvider)
              .when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('No se pudieron leer las rutinas.'),
                data: (rows) => Column(
                  children: [
                    if (rows.isEmpty)
                      const EmptyCard(
                        'Crea tu primera rutina.',
                        'Define tus ejercicios, series, reps y pesos una vez.',
                      ),
                    for (final routine in rows)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                routine.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                routine.focus,
                                style: const TextStyle(color: primary),
                              ),
                              const SizedBox(height: 12),
                              for (final exercise in routine.exercises)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    '${exercise.name} · ${exercise.sets} × ${exercise.reps} · ${formatLb(exercise.milliLb)} lb',
                                  ),
                                ),
                              FilledButton.icon(
                                key: Key('choose-routine-${routine.id}'),
                                onPressed: busy
                                    ? null
                                    : () => Navigator.pop(context, routine),
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Usar rutina'),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        OutlinedButton.icon(
          key: const Key('picker-create-routine'),
          onPressed: busy ? null : create,
          icon: const Icon(Icons.add),
          label: const Text('Crear rutina'),
        ),
      ],
    ),
  );
}
