import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/features/routines/application/providers.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';

/// UI decisions are explicit; the repository rechecks them in a transaction.
Future<String?> startRoutine(
  BuildContext context,
  WidgetRef ref,
  TrainingRoutine routine,
  DateTime day,
) async {
  final workouts = ref.read(workoutRepositoryProvider);
  final activeId = await workouts.activeId();
  String? replaceEmptyId;
  if (activeId != null) {
    final active = (await workouts.getWorkout(activeId))!;
    if (active.routineId != routine.id || active.performedOn != dateKey(day)) {
      if (!context.mounted) return null;
      final empty = active.setCount == 0;
      final decision = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ya tienes un entrenamiento en curso'),
          content: Text(
            '${active.title} · ${dayLabel(active.performedOn)}\n\n'
            '${empty ? 'Todavía no tiene series. Puedes sustituirlo por «${routine.name}» para ${dayLabel(dateKey(day))}.' : 'Ya tiene ${active.setCount} series registradas. Finalízalo o elimínalo antes de empezar otra sesión.'}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'continue'),
              child: const Text('Continuar entrenamiento'),
            ),
            if (empty)
              FilledButton(
                key: const Key('replace-empty-workout'),
                onPressed: () => Navigator.pop(dialogContext, 'replace'),
                child: const Text('Sustituir y usar rutina'),
              ),
          ],
        ),
      );
      if (decision == null || !context.mounted) return null;
      if (decision == 'continue') {
        ref
            .read(selectedDayProvider.notifier)
            .select(parseDay(active.performedOn));
        return activeId;
      }
      replaceEmptyId = decision == 'replace' ? activeId : null;
    }
  }
  final id = await ref
      .read(routineRepositoryProvider)
      .start(routine.id, day, replaceEmptySessionId: replaceEmptyId);
  ref.read(selectedDayProvider.notifier).select(day);
  return id;
}
