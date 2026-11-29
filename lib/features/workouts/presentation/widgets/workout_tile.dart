import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';

class WorkoutTile extends StatelessWidget {
  const WorkoutTile(this.workout, {super.key, this.onDelete});
  final WorkoutSummary workout;
  final Future<void> Function()? onDelete;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => context.push('/workouts/${workout.id}'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.fitness_center, color: primary, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${workout.focus} · ${workout.setCount} series',
                    style: const TextStyle(color: muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${dayLabel(workout.performedOn)} · ${formatLb(workout.volumeMilliLb)} lb·reps',
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              DeleteRecordButton(
                key: Key('delete-workout-${workout.id}'),
                kind: 'entrenamiento',
                name: '${workout.title} · ${dayLabel(workout.performedOn)}',
                consequence: 'Se eliminarán esta sesión y sus series del historial y de las estadísticas. Tu rutina se conservará.',
                onDelete: onDelete!,
              ),
            const Icon(Icons.chevron_right, color: muted),
          ],
        ),
      ),
    ),
  );
}
