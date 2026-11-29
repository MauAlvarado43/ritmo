import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';
import 'package:fitness_local_first/features/workouts/presentation/start_workout.dart';

class ActiveWorkoutAction extends ConsumerWidget {
  const ActiveWorkoutAction({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(activeWorkoutProvider)
      .when(
        loading: () => const LinearProgressIndicator(),
        error: (_, _) => TextButton(
          onPressed: () => ref.invalidate(activeWorkoutProvider),
          child: const Text('Reintentar entrenamiento activo'),
        ),
        data: (id) => FilledButton.icon(
          key: Key(id == null ? 'start-workout' : 'resume-workout'),
          onPressed: () => id == null
              ? startWorkout(context, ref)
              : context.push('/workouts/$id'),
          icon: Icon(id == null ? Icons.add : Icons.play_arrow),
          label: Text(
            id == null ? 'Nuevo entrenamiento' : 'Continuar entrenamiento',
          ),
        ),
      );
}
