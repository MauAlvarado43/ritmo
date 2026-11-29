import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/ui/data_badge.dart';
import 'package:fitness_local_first/ui/design.dart';

class RoutineExerciseEditorCard extends StatelessWidget {
  const RoutineExerciseEditorCard({
    super.key,
    required this.exercise,
    required this.index,
    required this.handle,
    required this.onEdit,
    required this.onRemove,
  });
  final RoutineExercise exercise;
  final int index;
  final Widget handle;
  final VoidCallback? onEdit, onRemove;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  exercise.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                key: Key('edit-routine-exercise-$index'),
                tooltip: 'Editar ejercicio',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Quitar ejercicio',
                onPressed: onRemove,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              DataBadge('${exercise.sets} series'),
              DataBadge(
                '${exercise.reps} repeticiones',
                tone: BadgeTone.repetitions,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  DataBadge(
                    '${formatLb(exercise.milliLb)} lb',
                    tone: BadgeTone.pounds,
                  ),
                  DataBadge(
                    '≈ ${(exercise.milliLb / 1000 * .45359237).toStringAsFixed(2)} kg',
                    tone: BadgeTone.kilograms,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ejercicio ${index + 1}',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ),
              handle,
            ],
          ),
        ],
      ),
    ),
  );
}
