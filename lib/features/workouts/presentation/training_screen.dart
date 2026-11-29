import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/features/routines/application/providers.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/routines/presentation/start_routine.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/destination_card.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/active_workout_action.dart';
import 'package:fitness_local_first/features/workouts/presentation/start_workout.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';

class TrainingScreen extends ConsumerStatefulWidget {
  const TrainingScreen({super.key});
  @override
  ConsumerState<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends ConsumerState<TrainingScreen> {
  bool busy = false;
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
  Widget build(BuildContext context) {
    final active = ref.watch(activeWorkoutProvider).value;
    return AppFrame(
      index: 1,
      title: 'Entrenar',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Vamos a entrenar.',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const DateSelector(),
          if (active != null) const ActiveWorkoutAction(),
          ref
              .watch(routinesProvider)
              .when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('No se pudieron leer tus rutinas.'),
                data: (rows) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (active == null && rows.isNotEmpty)
                      Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () =>
                              context.push('/routines/${rows.first.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'TU PRÓXIMA SESIÓN',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  rows.first.name,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  rows.first.focus,
                                  style: const TextStyle(color: primary),
                                ),
                                const SizedBox(height: 18),
                                FilledButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => start(rows.first),
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('Entrenar con esta rutina'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    SectionTitle(
                      'Mis rutinas',
                      action: TextButton(
                        onPressed: () => context.push('/routines'),
                        child: const Text('Ver biblioteca'),
                      ),
                    ),
                    if (rows.isEmpty)
                      const DestinationCard(
                        title: 'Crea tu primera rutina',
                        subtitle:
                            'Ejercicios, series, repeticiones y cargas listas',
                        icon: Icons.add,
                        route: '/routines',
                      ),
                    for (final r in rows)
                      Card(
                        child: ListTile(
                          key: Key('choose-routine-${r.id}'),
                          leading: const Icon(
                            Icons.fitness_center,
                            color: primary,
                          ),
                          title: Text(
                            r.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${r.focus}\n${r.exercises.length} ${r.exercises.length == 1 ? 'ejercicio' : 'ejercicios'} · Ver detalle',
                          ),
                          trailing: IconButton.filledTonal(
                            key: Key('training-start-routine-${r.id}'),
                            tooltip: 'Iniciar ${r.name}',
                            onPressed: busy ? null : () => start(r),
                            icon: const Icon(Icons.play_arrow_rounded),
                          ),
                          onTap: () => context.push('/routines/${r.id}'),
                        ),
                      ),
                  ],
                ),
              ),
          const SectionTitle('También puedes'),
          const DestinationCard(
            title: 'Salir a correr',
            subtitle: 'Inicia el cronómetro y el GPS',
            icon: Icons.directions_run,
            route: '/running',
          ),
          TextButton.icon(
            key: const Key('start-custom-workout'),
            onPressed: busy ? null : () => startWorkout(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Entrenar sin rutina'),
          ),
        ],
      ),
    );
  }
}
