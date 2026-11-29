import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/data/app_database.dart'
    hide RoutineExercise;
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/wear/data/wear_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

void main() {
  test('reordered IDs and defaults survive reopening and reach new sessions and the watch catalog', () async {
    final dir = await Directory.systemTemp.createTemp('ritmo-order-');
    final file = File('${dir.path}/data.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    try {
      var workouts = WorkoutRepository(db);
      var routines = RoutineRepository(db, workouts);
      final id = await routines.save('Torso', const [
        RoutineExercise(
          name: 'Press',
          group: 'Pecho',
          sets: 4,
          reps: 12,
          milliLb: 90000,
        ),
        RoutineExercise(
          name: 'Remo',
          group: 'Espalda',
          sets: 3,
          reps: 10,
          milliLb: 80000,
        ),
        RoutineExercise(
          name: 'Curl de muñeca',
          group: 'Antebrazo',
          sets: 2,
          reps: 15,
          milliLb: 15000,
        ),
      ]);
      final before = await routines.get(id);
      final oldSession = await routines.start(id, DateTime(2026, 10, 14));
      final order = [
        before.exercises[2],
        before.exercises[0],
        before.exercises[1],
      ];
      await routines.save(before.name, order, id: id);
      expect(
        (await workouts.getWorkout(oldSession))!.exercises.map((e) => e.name),
        ['Press', 'Remo', 'Curl de muñeca'],
      );
      await workouts.deleteWorkout(oldSession);
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      workouts = WorkoutRepository(db);
      routines = RoutineRepository(db, workouts);
      final after = await routines.get(id);
      expect(after.exercises.map((e) => e.id), order.map((e) => e.id));
      expect(after.exercises.map((e) => (e.sets, e.reps, e.milliLb)), [
        (2, 15, 15000),
        (4, 12, 90000),
        (3, 10, 80000),
      ]);
      final catalog = jsonDecode(await WearRepository(db).catalog()) as Map;
      final watchExercises =
          ((catalog['routines'] as List).single as Map)['exercises'] as List;
      expect(watchExercises.map((e) => e['id']), order.map((e) => e.id));
      expect(watchExercises.first['muscleGroup'], 'Antebrazo');
      final session = await routines.start(id, DateTime(2026, 10, 14));
      final workout = (await workouts.getWorkout(session))!;
      expect(
        workout.exercises.map((e) => e.name),
        after.exercises.map((e) => e.name),
      );
      expect(workout.exercises.map((e) => e.position), [0, 1, 2]);
      expect(workout.setCount, 0);
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });

  test(
    'specific muscle groups coexist with existing broad categories',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      try {
        const added = [
          'Antebrazo',
          'Lumbar',
          'Trapecio',
          'Cuádriceps',
          'Isquiotibiales',
          'Aductores',
          'Abductores',
          'Pantorrillas',
        ];
        expect(
          muscleGroups,
          containsAll([...added, 'Espalda', 'Piernas', 'General']),
        );
        final repository = RoutineRepository(db, WorkoutRepository(db));
        final id = await repository.save('Grupos', [
          for (final group in added)
            RoutineExercise(name: 'Trabajo $group', group: group),
        ]);
        expect((await repository.get(id)).exercises.map((e) => e.group), added);
      } finally {
        await db.close();
      }
    },
  );
}
