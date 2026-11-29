import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

void main() {
  // Persistence tests use separate files/executors in addition to their fixture.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late WorkoutRepository repo;
  var now = DateTime.utc(2026, 10, 12, 12);
  setUp(() {
    now = DateTime.utc(2026, 10, 12, 12);
    db = AppDatabase(NativeDatabase.memory());
    repo = WorkoutRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  test('save every action, finish, and compute history without join multiplication', () async {
    final id = await repo.startWorkout('  Tren superior  ');
    expect((await repo.getWorkout(id))!.title, 'Tren superior');
    final press = await repo.addExercise(id, 'Press de banca');
    final row = await repo.addExercise(id, 'Remo');
    await repo.addSet(press, repetitions: 10, weightGrams: 22500);
    await repo.addSet(press, repetitions: 8, weightGrams: 25000);
    await repo.addSet(row, repetitions: 12, weightGrams: 0);
    expect(await repo.watchHistory().first, isEmpty);
    now = now.add(const Duration(minutes: 45));
    await repo.finishWorkout(id);
    final workout = (await repo.getWorkout(id))!;
    expect(workout.isCompleted, isTrue);
    expect(workout.setCount, 3);
    expect(workout.volumeGrams, 425000);
    expect(workout.completedAtMs, now.millisecondsSinceEpoch);
    expect(workout.revision, 7);
    final history = await repo.watchHistory().first;
    expect(history.single.exerciseCount, 2);
    expect(history.single.setCount, 3);
    expect(history.single.volumeGrams, 425000);
    expect(history.single.id, id);
    final operations = await db.select(db.pendingOperations).get();
    expect(operations.length, 7);
    for (final op in operations) {
      expect(
        op.payloadSha256,
        sha256.convert(utf8.encode(op.payloadJson)).toString(),
      );
      final payload = jsonDecode(op.payloadJson) as Map<String, dynamic>;
      expect(payload['session']['id'], id);
      expect(payload['localRevision'], op.revision);
      expect(payload['baseLocalRevision'], op.baseRevision);
    }
  });

  test(
    'same stable UUID retry is idempotent and collision is rejected',
    () async {
      final id = await repo.startWorkout('Fuerza');
      const exerciseId = 'c0c1b8cf-ea8d-4c0b-885f-27a6907f3385';
      const setId = 'b52d54be-2c8b-400a-a169-56a236b878b7';
      await repo.addExercise(id, 'Sentadilla', exerciseId: exerciseId);
      await repo.addExercise(id, 'Sentadilla', exerciseId: exerciseId);
      await repo.addSet(
        exerciseId,
        repetitions: 5,
        weightGrams: 80000,
        setId: setId,
      );
      await repo.addSet(
        exerciseId,
        repetitions: 5,
        weightGrams: 80000,
        setId: setId,
      );
      await expectLater(
        repo.addSet(
          exerciseId,
          repetitions: 6,
          weightGrams: 80000,
          setId: setId,
        ),
        throwsA(isA<AppFailure>()),
      );
      await repo.finishWorkout(id);
      await repo.finishWorkout(id);
      expect((await repo.getWorkout(id))!.revision, 4);
      expect((await db.select(db.pendingOperations).get()).length, 4);
      expect((await repo.getWorkout(id))!.setCount, 1);
      await expectLater(
        repo.addSet(exerciseId, repetitions: 5, weightGrams: 80000),
        throwsA(isA<AppFailure>()),
      );
    },
  );

  test(
    'reject invalid entries and empty completion without partial changes',
    () async {
      await expectLater(repo.startWorkout('  '), throwsA(isA<AppFailure>()));
      final id = await repo.startWorkout('Pierna');
      await expectLater(repo.finishWorkout(id), throwsA(isA<AppFailure>()));
      await expectLater(repo.addExercise(id, ''), throwsA(isA<AppFailure>()));
      final exercise = await repo.addExercise(id, 'Sentadilla');
      await expectLater(
        repo.addSet(exercise, repetitions: 0, weightGrams: 10000),
        throwsA(isA<AppFailure>()),
      );
      await expectLater(
        repo.addSet(exercise, repetitions: 2, weightGrams: -1),
        throwsA(isA<AppFailure>()),
      );
      await expectLater(
        repo.addSet(
          exercise,
          repetitions: 2,
          weightGrams: 1,
          setId: 'not-a-uuid',
        ),
        throwsA(isA<AppFailure>()),
      );
      expect((await repo.getWorkout(id))!.revision, 2);
      expect((await db.select(db.pendingOperations).get()).length, 2);
    },
  );

  test('rollback aggregate and revision if journal commit fails', () async {
    final id = await repo.startWorkout('Fuerza');
    final exercise = await repo.addExercise(id, 'Press');
    await db.customStatement(
      "CREATE TRIGGER fail_journal BEFORE INSERT ON pending_operations BEGIN SELECT RAISE(ABORT, 'injected storage failure'); END",
    );
    await expectLater(
      repo.addSet(exercise, repetitions: 10, weightGrams: 20000),
      throwsException,
    );
    final workout = (await repo.getWorkout(id))!;
    expect(workout.setCount, 0);
    expect(workout.revision, 2);
    expect((await db.select(db.pendingOperations).get()).length, 2);
  });

  test(
    'only one active session and no accidental duplicate on concurrent start',
    () async {
      final ids = await Future.wait([
        repo.startWorkout('Primera'),
        repo.startWorkout('Segunda'),
      ]);
      expect(ids[0], ids[1]);
      expect((await db.select(db.workoutSessions).get()).length, 1);
      expect((await db.select(db.pendingOperations).get()).length, 1);
    },
  );

  test(
    'delete set, retry delete, and allocate order without collision',
    () async {
      final id = await repo.startWorkout('Fuerza');
      final exercise = await repo.addExercise(id, 'Press');
      final first = await repo.addSet(
        exercise,
        repetitions: 5,
        weightGrams: 10000,
      );
      final second = await repo.addSet(
        exercise,
        repetitions: 8,
        weightGrams: 20000,
      );
      await repo.removeSet(first);
      await repo.removeSet(first);
      await repo.addSet(exercise, repetitions: 3, weightGrams: 30000);
      final workout = (await repo.getWorkout(id))!;
      expect(workout.exercises.single.sets.first.id, second);
      expect(workout.exercises.single.sets.map((s) => s.position), [1, 2]);
      expect(workout.volumeGrams, 250000);
      expect(workout.revision, 6);
      final payload = jsonDecode(
        (await db.select(db.pendingOperations).get()).last.payloadJson,
      );
      expect(payload['session']['exercises'][0]['sets'].length, 2);
    },
  );

  test(
    'system clock going backwards cannot regress updated timestamp or end',
    () async {
      final id = await repo.startWorkout('Fuerza');
      now = now.subtract(const Duration(days: 1));
      final exercise = await repo.addExercise(id, 'Press');
      await repo.addSet(exercise, repetitions: 1, weightGrams: 0);
      await repo.finishWorkout(id);
      final workout = (await repo.getWorkout(id))!;
      expect(workout.updatedAtMs, workout.startedAtMs);
      expect(workout.completedAtMs, workout.startedAtMs);
      expect(workout.revision, 4);
    },
  );

  test(
    'SQLite enforces references, ranges, and non-null completed timestamp',
    () async {
      final id = await repo.startWorkout('Fuerza');
      await expectLater(
        db.customStatement(
          "INSERT INTO workout_sets (id, exercise_id, position, repetitions, weight_grams, recorded_at_ms) VALUES ('bad', 'missing', 0, 10, 10000, 1)",
        ),
        throwsException,
      );
      final exercise = await repo.addExercise(id, 'Press');
      await expectLater(
        db.customStatement(
          "INSERT INTO workout_sets (id, exercise_id, position, repetitions, weight_grams, recorded_at_ms) VALUES ('bad', ?, 0, 0, 10000, 1)",
          [exercise],
        ),
        throwsException,
      );
      await expectLater(
        db.customStatement(
          "UPDATE workout_sessions SET status = 'completed', completed_at_ms = NULL WHERE id = ?",
          [id],
        ),
        throwsException,
      );
      expect((await repo.getWorkout(id))!.status, 'in_progress');
      expect(
        (await db.customSelect('PRAGMA foreign_key_check').get()),
        isEmpty,
      );
    },
  );

  test('history sorts sessions by start descending', () async {
    final first = await repo.startWorkout('Primero');
    final a = await repo.addExercise(first, 'Press');
    await repo.addSet(a, repetitions: 1, weightGrams: 0);
    await repo.finishWorkout(first);
    now = now.add(const Duration(days: 1));
    final second = await repo.startWorkout('Segundo');
    final b = await repo.addExercise(second, 'Press');
    await repo.addSet(b, repetitions: 1, weightGrams: 0);
    await repo.finishWorkout(second);
    expect((await repo.watchHistory().first).map((w) => w.id), [second, first]);
  });

  test('real file survives close/reopen with active session, device ID, and journal', () async {
    final dir = await Directory.systemTemp.createTemp('fitness-persistence-');
    final file = File('${dir.path}/fitness.sqlite');
    AppDatabase? disk;
    try {
      disk = AppDatabase(NativeDatabase(file));
      var repository = WorkoutRepository(disk);
      final id = await repository.startWorkout('Pierna');
      final exercise = await repository.addExercise(id, 'Sentadilla');
      final set = await repository.addSet(
        exercise,
        repetitions: 8,
        weightGrams: 82500,
      );
      final before = (await repository.getWorkout(id))!;
      await disk.close();
      disk = AppDatabase(NativeDatabase(file));
      repository = WorkoutRepository(disk);
      expect(await repository.watchActiveId().first, id);
      final reopened = (await repository.getWorkout(id))!;
      expect(reopened.originDeviceId, before.originDeviceId);
      expect(reopened.exercises.single.sets.single.id, set);
      expect(reopened.volumeGrams, 660000);
      expect((await disk.select(disk.pendingOperations).get()).length, 3);
      await repository.finishWorkout(id);
      await disk.close();
      disk = AppDatabase(NativeDatabase(file));
      repository = WorkoutRepository(disk);
      expect(await repository.watchActiveId().first, isNull);
      expect((await repository.watchHistory().first).single.id, id);
      expect(
        (await disk.customSelect('PRAGMA integrity_check').get())
            .single
            .data
            .values
            .single,
        'ok',
      );
    } finally {
      await disk?.close();
      await dir.delete(recursive: true);
    }
  });
}
