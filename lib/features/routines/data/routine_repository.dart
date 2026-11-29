import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart'
    hide RoutineExercise;
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/validation.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

class RoutineRepository {
  RoutineRepository(this.db, this.workouts, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;
  final AppDatabase db;
  final WorkoutRepository workouts;
  final DateTime Function() now;
  static const uuid = Uuid();
  Stream<List<TrainingRoutine>> watch() => db
      .customSelect(
        'SELECT r.id FROM workout_routines r LEFT JOIN routine_exercises e ON e.routine_id = r.id GROUP BY r.id ORDER BY r.name',
        readsFrom: {db.workoutRoutines, db.routineExercises},
      )
      .watch()
      .asyncMap(
        (rows) async => [
          for (final row in rows) await get(row.read<String>('id')),
        ],
      );
  Future<TrainingRoutine> get(String id) async {
    final r = await (db.select(
      db.workoutRoutines,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (r == null) throw const AppFailure('La rutina no existe.');
    final es =
        await (db.select(db.routineExercises)
              ..where((e) => e.routineId.equals(id))
              ..orderBy([(e) => OrderingTerm.asc(e.position)]))
            .get();
    return TrainingRoutine(
      id: r.id,
      name: r.name,
      exercises: [
        for (final e in es)
          RoutineExercise(
            id: e.id,
            name: e.name,
            group: e.muscleGroup,
            sets: e.targetSets,
            reps: e.targetReps,
            milliLb: e.defaultMilliLb,
          ),
      ],
    );
  }

  Future<String> save(
    String name,
    List<RoutineExercise> exercises, {
    String? id,
  }) async {
    final validName = validateName(name, 'La rutina');
    if (exercises.isEmpty || exercises.length > 100) {
      throw const AppFailure('Agrega entre 1 y 100 ejercicios.');
    }
    for (final e in exercises) {
      validateName(e.name, 'El ejercicio');
      if (!muscleGroups.contains(e.group) ||
          e.sets < 1 ||
          e.sets > 50 ||
          e.reps < 1 ||
          e.reps > 1000 ||
          e.milliLb < 0 ||
          e.milliLb > 4400000) {
        throw const AppFailure(
          'Revisa las series, repeticiones y carga de la rutina.',
        );
      }
    }
    return db.transaction(() async {
      final key = id ?? uuid.v4();
      final old = await (db.select(
        db.workoutRoutines,
      )..where((r) => r.id.equals(key))).getSingleOrNull();
      if (id != null && old == null) {
        throw const AppFailure('La rutina ya no existe.');
      }
      final ms = now().millisecondsSinceEpoch;
      await db
          .into(db.workoutRoutines)
          .insertOnConflictUpdate(
            WorkoutRoutinesCompanion.insert(
              id: key,
              name: validName,
              createdAtMs: old?.createdAtMs ?? ms,
              updatedAtMs: max(ms, old?.updatedAtMs ?? ms),
            ),
          );
      final oldRows = await (db.select(
        db.routineExercises,
      )..where((e) => e.routineId.equals(key))).get();
      final oldIds = oldRows.map((e) => e.id).toSet();
      await (db.delete(
        db.routineExercises,
      )..where((e) => e.routineId.equals(key))).go();
      for (var i = 0; i < exercises.length; i++) {
        final e = exercises[i];
        if (e.id != null && !oldIds.contains(e.id)) {
          throw const AppFailure('El ejercicio pertenece a otra rutina.');
        }
        await db
            .into(db.routineExercises)
            .insert(
              RoutineExercisesCompanion.insert(
                id: e.id ?? uuid.v4(),
                routineId: key,
                name: e.name.trim(),
                muscleGroup: e.group,
                position: i,
                targetSets: e.sets,
                targetReps: e.reps,
                defaultMilliLb: e.milliLb,
              ),
            );
      }
      return key;
    });
  }

  Future<void> remove(String id) => db.transaction(() async {
    await (db.delete(
      db.routineExercises,
    )..where((e) => e.routineId.equals(id))).go();
    await (db.delete(db.workoutRoutines)..where((r) => r.id.equals(id))).go();
  });
  Future<String> start(
    String id,
    DateTime day, {
    String? replaceEmptySessionId,
  }) => db.transaction(() async {
    final r = await get(id);
    final active = await workouts.activeId();
    if (active != null) {
      final session = (await workouts.getWorkout(active))!;
      if (session.routineId == id && session.performedOn == dateKey(day)) {
        return active;
      }
      if (replaceEmptySessionId != active || session.setCount != 0) {
        throw const AppFailure(
          'Ya tienes otro entrenamiento en curso. Finalízalo o elimínalo antes de iniciar esta rutina.',
        );
      }
      await workouts.deleteWorkout(active);
    }
    final session = await workouts.startWorkout(
      r.name,
      day: day,
      focus: r.focus,
      routineId: id,
    );
    for (final e in r.exercises) {
      await workouts.addExercise(
        session,
        e.name,
        muscleGroup: e.group,
        targetSets: e.sets,
        targetReps: e.reps,
        defaultMilliLb: e.milliLb,
      );
    }
    await workouts.toggleTimer(session);
    return session;
  });
}
