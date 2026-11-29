import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/ui/design.dart';

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.completed,
    required this.busy,
    required this.onAddSet,
    required this.onEditSet,
    required this.onRemoveSet,
  });
  final RecordedExercise exercise;
  final bool completed, busy;
  final VoidCallback onAddSet;
  final ValueChanged<RecordedSet> onEditSet, onRemoveSet;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (exercise.sets.isEmpty)
            const Text(
              'Tu primera serie está por venir.',
              style: TextStyle(color: muted),
            ),
          for (var i = 0; i < exercise.sets.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 15,
                backgroundColor: Colors.white.withValues(alpha: .07),
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ),
              title: Text(
                '${exercise.sets[i].repetitions} repeticiones × ${formatLb(exercise.sets[i].loadMilliLb)} lb',
              ),
              subtitle: Text(
                kgEquivalent(formatLb(exercise.sets[i].loadMilliLb)),
                style: const TextStyle(fontSize: 12, color: muted),
              ),
              onTap: busy ? null : () => onEditSet(exercise.sets[i]),
              trailing: completed
                  ? const Icon(Icons.edit_outlined, size: 17, color: muted)
                  : IconButton(
                      tooltip: 'Eliminar serie ${i + 1}',
                      onPressed: busy
                          ? null
                          : () => onRemoveSet(exercise.sets[i]),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 19,
                        color: muted,
                      ),
                    ),
            ),
          if (!completed)
            OutlinedButton.icon(
              key: Key('add-set-${exercise.id}'),
              onPressed: busy ? null : onAddSet,
              icon: const Icon(Icons.add, size: 17),
              label: const Text('Registrar serie'),
            ),
        ],
      ),
    ),
  );
}
