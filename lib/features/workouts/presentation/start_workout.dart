import 'package:fitness_local_first/features/settings/application/providers.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/routines/presentation/start_routine.dart';
import 'package:fitness_local_first/features/routines/presentation/widgets/routine_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/start_dialog.dart';

Future<void> startWorkout(BuildContext context, WidgetRef ref) async {
  String? id;
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => StartWorkoutDialog(
      day: ref.read(selectedDayProvider),
      initialFocus:
          ref.read(personalSettingsProvider).value?.defaultFocus ?? 'General',
      onUseRoutine: (day) async {
        final routine = await pickRoutine(context, day);
        if (routine == null || !context.mounted) return false;
        id = await startRoutine(context, ref, routine, day);
        if (id == null) return false;
        final workout = await ref
            .read(workoutRepositoryProvider)
            .getWorkout(id!);
        ref
            .read(selectedDayProvider.notifier)
            .select(parseDay(workout!.performedOn));
        return true;
      },
      onSave: (name, day, focus) async {
        id = await ref
            .read(workoutRepositoryProvider)
            .startWorkout(name, day: day, focus: focus);
        ref.read(selectedDayProvider.notifier).select(day);
      },
    ),
  );
  if (saved == true && context.mounted) context.go('/workouts/$id');
}
