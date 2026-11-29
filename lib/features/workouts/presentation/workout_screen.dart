import 'package:flutter/material.dart';
import 'package:fitness_local_first/features/wear/application/wear_sync.dart';
import 'package:fitness_local_first/features/wear/data/wear_control_repository.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/pulse/presentation/pulse_card.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/exercise_card.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/name_dialog.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/set_dialog.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/storage_error.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/data_badge.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/features/workouts/domain/training_guide.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/exercise_picker.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/rest_countdown.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/workout_detail.dart';
import 'package:fitness_local_first/features/routines/presentation/start_routine.dart';
import 'package:fitness_local_first/features/routines/presentation/widgets/routine_picker.dart';
import 'package:fitness_local_first/ui/live_timer.dart';
import 'package:fitness_local_first/ui/session_actions.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/quick_set_recorder.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  bool working = false, showDetails = false;
  DateTime? lastSaveAt;
  Future<void> action(
    Future<void> Function() call, {
    bool finish = false,
  }) async {
    if (working) return;
    setState(() => working = true);
    try {
      await call();
      if (mounted && finish) context.go('/');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  Future<void> addExercise(String initialGroup) async {
    setState(() => working = true);
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => NameDialog(
        title: 'Agregar ejercicio',
        label: 'Ejercicio',
        hint: 'Ej. Press de banca',
        submitLabel: 'Agregar',
        initialGroup: muscleGroups.contains(initialGroup)
            ? initialGroup
            : initialGroup
                  .split(' + ')
                  .firstWhere(
                    (g) => muscleGroups.contains(g),
                    orElse: () => 'General',
                  ),
        onSave: (_) async {},
        onGroupSave: (name, group) async {
          await ref
              .read(workoutRepositoryProvider)
              .addExercise(widget.id, name, muscleGroup: group);
        },
      ),
    );
    if (mounted) setState(() => working = false);
  }

  Future<void> useCatalog() async {
    final catalog = ref.read(catalogProvider).value ?? [];
    if (catalog.isEmpty) return;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Tus ejercicios',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
            ),
            for (final c in catalog)
              ListTile(
                title: Text(c.name),
                subtitle: Text(c.muscleGroup),
                onTap: () => Navigator.pop(context, c.id),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    final c = catalog.firstWhere((c) => c.id == chosen);
    await action(() async {
      await ref
          .read(workoutRepositoryProvider)
          .addExercise(widget.id, c.name, muscleGroup: c.muscleGroup);
    });
  }

  Future<void> addSet(RecordedExercise exercise, {RecordedSet? editing}) async {
    setState(() => working = true);
    try {
      final last =
          editing ??
          await ref.read(workoutRepositoryProvider).lastSet(exercise.id);
      if (!mounted) return;
      await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => SetDialog(
          exerciseName: exercise.name,
          lastSet: last,
          onSave: (reps, load) async {
            if (editing != null) {
              await ref
                  .read(workoutRepositoryProvider)
                  .editSet(editing.id, reps, load);
            } else {
              await ref
                  .read(workoutRepositoryProvider)
                  .addSet(
                    exercise.id,
                    repetitions: reps,
                    weightGrams: milliLbToGrams(load),
                    weightMilliLb: load,
                  );
            }
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workoutProvider(widget.id));
    final guideState = ref.watch(trainingGuideProvider(widget.id));
    final onWatch =
        (ref.watch(wearReceiptsProvider).value ?? []).any(
          (r) => r.id == widget.id && r.state == 'applied',
        ) &&
        state.value?.isCompleted == false;
    final guide = guideState.value ?? const TrainingGuide();
    final w = state.value;
    Future<void> picker() =>
        ref.read(trainingGuideRepositoryProvider).picker(widget.id);
    Future<void> finish(Workout workout) async {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('¿Terminamos por hoy?'),
          content: Text(
            workout.setCount == 0
                ? 'Aún no registraste series. Puedes cerrar esta sesión sin guardarla. Tu rutina se conserva.'
                : '${workout.setCount} series guardadas. Tu sesión aparecerá en Progreso.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Continuar'),
            ),
            FilledButton(
              key: const Key('confirm-finish-workout'),
              onPressed: () => Navigator.pop(c, true),
              child: Text(
                workout.setCount == 0
                    ? 'Cerrar sin guardar'
                    : 'Guardar y terminar',
              ),
            ),
          ],
        ),
      );
      if (yes == true) {
        await action(
          () => workout.setCount == 0
              ? ref.read(workoutRepositoryProvider).deleteWorkout(workout.id)
              : ref.read(workoutRepositoryProvider).finishWorkout(workout.id),
          finish: true,
        );
      }
    }

    Widget footer(Widget child) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: SizedBox(width: double.infinity, child: child),
    );
    Widget content(Workout workout) {
      if (workout.isCompleted) {
        return WorkoutDetail(
          workout: workout,
          busy: working,
          onEdit: (e, s) => addSet(e, editing: s),
        );
      }
      final selected = workout.exercises
          .where((e) => e.id == guide.selectedId)
          .firstOrNull;
      Widget strip() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: LiveTimer(
                elapsedMs: workout.elapsedMs,
                startedAtMs: workout.timerStartedAtMs,
              ),
            ),
            Text(
              onWatch
                  ? 'En tu reloj'
                  : workout.timerStartedAtMs == null
                  ? 'En pausa'
                  : 'En curso',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            if (!onWatch) ...[
              const SizedBox(height: 16),
              SessionActions(
                running: workout.timerStartedAtMs != null,
                pauseKey: const Key('pause-workout'),
                finishKey: const Key('finish-workout'),
                onPause: working
                    ? null
                    : () => action(
                        () => ref
                            .read(workoutRepositoryProvider)
                            .toggleTimer(workout.id),
                      ),
                onFinish: working ? null : () => finish(workout),
              ),
            ],
          ],
        ),
      );
      if (onWatch) {
        return Column(
          children: [
            strip(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'Registrando desde tu reloj',
                    style: TextStyle(color: primary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    selected?.name ?? workout.title,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${workout.setCount} series realizadas',
                    style: const TextStyle(color: muted),
                  ),
                  for (final e in workout.exercises.where(
                    (e) => e.sets.isNotEmpty,
                  )) ...[
                    SectionTitle(e.name),
                    Text(
                      '${e.sets.last.repetitions} repeticiones · ${formatLb(e.sets.last.loadMilliLb)} lb',
                    ),
                  ],
                  PulseCard(
                    activityId: workout.id,
                    kind: 'workout',
                    active: workout.timerStartedAtMs != null,
                  ),
                ],
              ),
            ),
            footer(
              FilledButton.icon(
                key: const Key('take-control-phone'),
                onPressed: working
                    ? null
                    : () => action(() async {
                        await WearControlRepository(ref.read(databaseProvider))
                            .requestPhone(workout.id);
                        await ref.read(wearSyncProvider.notifier).sync();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Esperando la confirmación del reloj…',
                              ),
                            ),
                          );
                        }
                      }),
                icon: const Icon(Icons.phone_android),
                label: const Text('Continuar desde el celular'),
              ),
            ),
          ],
        );
      }
      if (showDetails) {
        return Column(
          children: [
            strip(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  for (final e in workout.exercises)
                    ExerciseCard(
                      exercise: e,
                      completed: false,
                      busy: working,
                      onAddSet: () => addSet(e),
                      onEditSet: (s) => addSet(e, editing: s),
                      onRemoveSet: (s) => action(
                        () =>
                            ref.read(workoutRepositoryProvider).removeSet(s.id),
                      ),
                    ),
                ],
              ),
            ),
            footer(
              OutlinedButton(
                onPressed: () => setState(() => showDetails = false),
                child: const Text('Volver a entrenar'),
              ),
            ),
          ],
        );
      }
      if (selected != null && guide.phase == 'record') {
        return Column(
          children: [
            strip(),
            Expanded(
              child: QuickSetRecorder(
                key: ValueKey('record:${selected.id}:${selected.sets.length}'),
                workout: workout,
                guide: guide,
                onChange: () => action(picker),
                onSaved: () {
                  if (mounted) setState(() => lastSaveAt = DateTime.now());
                },
              ),
            ),
          ],
        );
      }
      if (selected != null &&
          (guide.phase == 'rest' || guide.phase == 'done')) {
        final done = guide.phase == 'done';
        return Column(
          children: [
            strip(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 22),
                  Icon(
                    done ? Icons.check_circle_outline : Icons.check,
                    color: primary,
                    size: 58,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    done ? 'Ejercicio completo' : 'Serie guardada',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(selected.name, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(
                    '${selected.sets.length}${selected.targetSets == null ? '' : '/${selected.targetSets}'} series realizadas',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: primary),
                  ),
                  if (selected.sets.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          DataBadge(
                            '${selected.sets.last.repetitions} repeticiones',
                            tone: BadgeTone.repetitions,
                          ),
                          DataBadge(
                            '${formatLb(selected.sets.last.loadMilliLb)} lb',
                            tone: BadgeTone.pounds,
                          ),
                          DataBadge(
                            '≈ ${formatKg(selected.sets.last.weightGrams)} kg',
                            tone: BadgeTone.kilograms,
                          ),
                        ],
                      ),
                    ),
                  if (!done)
                    RestCountdown(
                      workout: workout,
                      restElapsedMs: guide.restElapsedMs,
                    ),
                  TextButton.icon(
                    onPressed: working ? null : () => action(picker),
                    icon: const Icon(Icons.fitness_center),
                    label: const Text('Cambiar ejercicio'),
                  ),
                  if (done)
                    OutlinedButton(
                      onPressed: working
                          ? null
                          : () => action(
                              () => ref
                                  .read(trainingGuideRepositoryProvider)
                                  .choose(workout.id, selected.id, extra: true),
                            ),
                      child: const Text('Añadir una serie extra'),
                    ),
                ],
              ),
            ),
            footer(
              FilledButton.icon(
                key: const Key('next-training-step'),
                onPressed: working
                    ? null
                    : () {
                        if (lastSaveAt != null &&
                            DateTime.now()
                                    .difference(lastSaveAt!)
                                    .inMilliseconds <
                                400) {
                          return;
                        }
                        action(
                          done
                              ? picker
                              : () => ref
                                    .read(trainingGuideRepositoryProvider)
                                    .nextSet(workout.id),
                        );
                      },
                icon: Icon(done ? Icons.fitness_center : Icons.play_arrow),
                label: Text(
                  done
                      ? 'Elegir siguiente ejercicio'
                      : 'Empezar serie ${selected.sets.length + 1}',
                ),
              ),
            ),
          ],
        );
      }
      return Column(
        children: [
          strip(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                ExercisePicker(
                  workout: workout,
                  busy: working,
                  onChoose: (e) => action(
                    () => ref
                        .read(trainingGuideRepositoryProvider)
                        .choose(workout.id, e.id),
                  ),
                ),
                if (workout.exercises.isEmpty)
                  const EmptyCard(
                    'Agrega tu primer ejercicio.',
                    'O usa una rutina que ya hayas preparado.',
                  ),
                const SizedBox(height: 18),
                if (workout.setCount == 0 && workout.routineId == null) ...[
                  OutlinedButton.icon(
                    key: const Key('apply-routine'),
                    onPressed: working
                        ? null
                        : () => action(() async {
                            final r = await pickRoutine(
                              context,
                              parseDay(workout.performedOn),
                            );
                            if (r == null || !context.mounted) return;
                            final id = await startRoutine(
                              context,
                              ref,
                              r,
                              parseDay(workout.performedOn),
                            );
                            if (id != null && context.mounted) {
                              context.go('/workouts/$id');
                            }
                          }),
                    icon: const Icon(Icons.playlist_play),
                    label: const Text('Usar una rutina'),
                  ),
                  const SizedBox(height: 12),
                ],
                OutlinedButton.icon(
                  key: const Key('add-exercise'),
                  onPressed: working ? null : () => addExercise(workout.focus),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar ejercicio'),
                ),
                if ((ref.watch(catalogProvider).value ?? []).isNotEmpty) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: working ? null : useCatalog,
                    child: const Text('Elegir de mis ejercicios'),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(w?.title ?? 'Entrenamiento'),
        leading: IconButton(
          tooltip: 'Volver',
          onPressed: working
              ? null
              : () {
                  if (w != null &&
                      !w.isCompleted &&
                      !onWatch &&
                      (guide.phase != 'pick' || showDetails)) {
                    setState(() => showDetails = false);
                    action(picker);
                  } else if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                },
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          if (w != null && w.deletedAtMs == null)
            PopupMenuButton<String>(
              key: const Key('workout-options'),
              enabled: !working,
              onSelected: (v) {
                if (v == 'review') setState(() => showDetails = true);
              },
              itemBuilder: (_) => [
                if (!onWatch)
                  const PopupMenuItem(
                    value: 'review',
                    child: Text('Ver y corregir series'),
                  ),
              ],
            ),
          if (w != null && w.deletedAtMs == null)
            DeleteRecordButton(
              key: Key('delete-workout-${w.id}'),
              kind: 'entrenamiento',
              name: w.title,
              enabled: !working,
              onDelete: () async {
                await ref.read(workoutRepositoryProvider).deleteWorkout(w.id);
                if (context.mounted) context.go('/');
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => StorageError(
                retry: () => ref.invalidate(workoutProvider(widget.id)),
              ),
              data: (w) => w == null || w.deletedAtMs != null
                  ? const Center(
                      child: Text(
                        'Este entrenamiento no existe o fue eliminado.',
                      ),
                    )
                  : content(w),
            ),
          ),
        ),
      ),
    );
  }
}
