import 'package:flutter/material.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/muscle_group_divider.dart';

class ExercisePicker extends StatelessWidget {
  const ExercisePicker({
    super.key,
    required this.workout,
    required this.onChoose,
    this.busy = false,
  });
  final Workout workout;
  final ValueChanged<RecordedExercise> onChoose;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final pending = workout.exercises
        .where((e) => e.targetSets == null || e.sets.length < e.targetSets!)
        .toList();
    final done = workout.exercises
        .where((e) => e.targetSets != null && e.sets.length >= e.targetSets!)
        .toList();
    Widget tile(RecordedExercise e) => Card(
      child: ListTile(
        key: Key('choose-exercise-${e.id}'),
        minVerticalPadding: 16,
        leading: Icon(
          done.contains(e) ? Icons.check : Icons.fitness_center,
          color: done.contains(e) ? Colors.greenAccent : primary,
        ),
        title: Text(
          e.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${e.muscleGroup} · ${e.targetReps ?? '—'} repeticiones sugeridas',
        ),
        trailing: Text(
          '${e.sets.length}${e.targetSets == null ? '' : '/${e.targetSets}'}',
          style: const TextStyle(color: primary, fontWeight: FontWeight.w700),
        ),
        onTap: busy ? null : () => onChoose(e),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '¿Qué ejercicio sigue?',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        const Text(
          'El orden lo eliges tú. Los terminados quedan abajo.',
          style: TextStyle(color: muted),
        ),
        for (final (i, e) in pending.indexed) ...[
          if (i == 0 || pending[i - 1].muscleGroup != e.muscleGroup)
            MuscleGroupDivider(e.muscleGroup),
          tile(e),
        ],
        if (pending.isEmpty && done.isNotEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Text(
              'Todos los ejercicios están completos.',
              style: TextStyle(color: primary),
            ),
          ),
        if (done.isNotEmpty)
          ExpansionTile(
            key: const Key('completed-exercises'),
            title: Text('Terminados · ${done.length}'),
            children: done.map(tile).toList(),
          ),
      ],
    );
  }
}
