import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart'
    hide RoutineExercise;
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/health_access.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/health/application/health_importer.dart';
import 'package:fitness_local_first/features/health/application/providers.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/nutrition/data/food_repository.dart';
import 'package:fitness_local_first/features/nutrition/data/nutrition_repository.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/features/hydration/data/water_repository.dart';
import 'package:fitness_local_first/features/pulse/data/pulse_repository.dart';

import 'health_test.dart' show FakeHealthSource, healthRecord;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());

  test('routine snapshots retain targets and stable IDs, never log planned work, and allow any order', () async {
    var now = DateTime(2026, 10, 12, 12);
    final w = WorkoutRepository(db, clock: () => now),
        r = RoutineRepository(
          db,
          WorkoutRepository(db, clock: () => now),
          clock: () => now,
        );
    final id = await r.save('Torso', const [
      RoutineExercise(
        name: 'Press',
        group: 'Pecho',
        sets: 3,
        reps: 10,
        milliLb: 45000,
      ),
      RoutineExercise(
        name: 'Remo',
        group: 'Espalda',
        sets: 4,
        reps: 12,
        milliLb: 60000,
      ),
    ]);
    final routine = await r.get(id);
    await r.save(routine.name, routine.exercises, id: id);
    expect((await r.get(id)).exercises.first.id, routine.exercises.first.id);
    final session = await r.start(id, DateTime(2024, 6, 10));
    var workout = (await w.getWorkout(session))!;
    expect(workout.performedOn, '2024-06-10');
    expect(workout.focus, 'Pecho + Espalda');
    expect(workout.timerStartedAtMs, now.millisecondsSinceEpoch);
    expect(workout.setCount, 0);
    expect(workout.volumeGrams, 0);
    expect(workout.exercises.first.targetSets, 3);
    expect(workout.exercises.last.defaultMilliLb, 60000);
    // Repeated start resumes the active workout without duplicating its exercises.
    expect(await r.start(id, DateTime(2024, 6, 10)), session);
    final second = workout.exercises.last;
    now = now.add(const Duration(seconds: 20));
    await w.addSet(
      second.id,
      repetitions: 11,
      weightGrams: milliLbToGrams(65000),
      weightMilliLb: 65000,
    );
    expect((await w.getWorkout(session))!.exercises.first.sets, isEmpty);
    await r.save('Rutina cambiada', const [
      RoutineExercise(name: 'Sentadilla', group: 'Piernas', milliLb: 90000),
    ], id: id);
    await r.remove(id);
    workout = (await w.getWorkout(session))!;
    expect(workout.title, 'Torso');
    expect(workout.exercises.first.name, 'Press');
    expect(workout.exercises.last.targetReps, 12);
    await w.finishWorkout(session);
    final next = await w.startWorkout('Otro día');
    final e = await w.addExercise(next, 'Remo', muscleGroup: 'Espalda');
    expect((await w.lastSet(e))!.loadMilliLb, 65000);
    expect((await w.lastSet(e))!.repetitions, 11);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    final journal = (await db.select(db.pendingOperations).get()).last;
    expect(
      journal.payloadSha256,
      sha256.convert(utf8.encode(journal.payloadJson)).toString(),
    );
    await expectLater(r.save('Vacía', []), throwsA(isA<AppFailure>()));
  });

  test('food portions calculate exactly, menus can be reused on dated meals and edits never rewrite history', () async {
    var now = DateTime(2026, 10, 12, 12);
    final foods = FoodRepository(db),
        nutrition = NutritionRepository(db, clock: () => now);
    await foods.save(
      'Arroz',
      '100 g',
      130,
      protein: 2700,
      carbs: 28000,
      fat: 300,
    );
    final food = (await foods.watch().first).single,
        p = FoodRepository.portion((await foods.watch().first).single)
            .withQuantity(1500);
    expect(p.kcal, 195);
    expect(p.scale(p.proteinMilliG!), 4050);
    expect(parseMacro('2,700'), 2700);
    expect(macroLabel(20000), '20');
    await nutrition.saveMenu(
      'Arroz favorito',
      '',
      195,
      'Comida',
      components: [p],
    );
    final menu = (await nutrition.watchMenus().first).single;
    for (final day in ['2024-06-10', '2024-06-11']) {
      await nutrition.saveMeal(
        day,
        menu.name,
        menu.description,
        menu.kcal,
        menu.mealType,
        menuId: menu.id,
        minuteOfDay: 13 * 60 + 45,
        components: FoodPortion.decode(menu.componentsJson),
      );
    }
    final meal = (await nutrition.watchMeals().first).last;
    now = now.add(const Duration(days: 1));
    await nutrition.saveMeal(
      '2024-06-10',
      meal.name,
      meal.description,
      meal.kcal,
      meal.mealType,
      id: meal.id,
      minuteOfDay: 22 * 60 + 15,
    );
    final edited = (await nutrition.watchMeals().first).singleWhere(
      (m) => m.id == meal.id,
    );
    expect(edited.minuteOfDay, 1335);
    expect(edited.createdAtMs, meal.createdAtMs);
    expect(edited.menuId, menu.id);
    await foods.save('Nuevo arroz', '200 g', 250, id: food.id);
    await foods.remove(food.id);
    await nutrition.removeMenu(menu.id);
    expect(FoodPortion.decode(edited.componentsJson).single.name, 'Arroz');
    expect(edited.kcal, 195);
    expect((await nutrition.watchMeals().first).length, 2);
    await expectLater(
      nutrition.saveMeal(
        '2024-06-10',
        'Mal',
        '',
        100,
        'Comida',
        components: [p],
      ),
      throwsA(isA<AppFailure>()),
    );
    await expectLater(
      nutrition.saveMeal(
        '2024-06-10',
        'Hora',
        '',
        100,
        'Comida',
        minuteOfDay: 1440,
      ),
      throwsA(isA<AppFailure>()),
    );
  });

  test('water is dated and editable, same quantities are separate drinks with preserved creation time', () async {
    final r = WaterRepository(db, clock: () => DateTime(2026, 10, 12, 12, 30));
    await r.save('2024-06-10', 250);
    await r.save('2024-06-10', 250);
    await r.save('2024-06-11', 500, minute: 600);
    final rows = await r.watch().first;
    expect(rows.map((w) => w.id).toSet().length, 3);
    final row = rows.last;
    await r.save('2024-06-09', 350, minute: 480, id: row.id);
    final edited = (await r.watch().first).singleWhere((w) => w.id == row.id);
    expect(edited.performedOn, '2024-06-09');
    expect(edited.minuteOfDay, 480);
    expect(edited.createdAtMs, row.createdAtMs);
    await r.remove(row.id);
    expect((await r.watch().first).length, 2);
    await expectLater(r.save('2024-06-10', 0), throwsA(isA<AppFailure>()));
  });

  test('late Watch samples follow measurement intervals, excluding pauses and other activities', () async {
    var time = DateTime(2026, 10, 12, 12);
    final repo = PulseRepository(db, clock: () => time),
        device = const Uuid().v4();
    Map<String, dynamic> sample(int at) {
      final payload = jsonEncode({
        'version': 1,
        'id': const Uuid().v4(),
        'deviceId': device,
        'bpmMilli': 120000,
        'measuredAtMs': at,
        'simulated': false,
      });
      return {
        'payloadJson': payload,
        'sha256': sha256.convert(utf8.encode(payload)).toString(),
      };
    }

    final first = time.millisecondsSinceEpoch;
    await repo.setActivity('workout', 'session');
    await repo.setActivity('workout', 'session');
    time = time.add(const Duration(seconds: 10));
    await repo.setActivity(null, null);
    time = time.add(const Duration(seconds: 10));
    await repo.setActivity('run', 'run');
    time = time.add(const Duration(seconds: 10));
    await repo.setActivity(null, null);
    final samples = [
      sample(first - 1),
      sample(first + 5000),
      sample(first + 10000),
      sample(first + 15000),
      sample(first + 25000),
      sample(first + 30000),
    ];
    await repo.importPulse(samples);
    await repo.importPulse(samples);
    expect((await repo.watchActivity('workout', 'session').first).length, 1);
    expect((await repo.watchActivity('run', 'run').first).length, 1);
    expect((await db.select(db.heartSamples).get()).length, 6);
    expect((await db.select(db.pulseWindows).get()).length, 2);
  });

  test('automatic sleep check uses only granted sleep permission, updates and deduplicates without authorization prompts', () async {
    final now = DateTime.now(), source = FakeHealthSource();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        healthSourceProvider.overrideWithValue(source),
      ],
    );
    try {
      final importer = container.read(healthImporterProvider.notifier);
      await importer.checkSleep(now);
      expect(source.requested, isNull);
      expect(source.calls, isEmpty);
      source.access = const HealthAccess(
        available: true,
        grantedKinds: {'sleep', 'weight'},
      );
      final start = now.subtract(const Duration(hours: 9)),
          end = now.subtract(const Duration(hours: 1));
      source.records.add(
        healthRecord(
          'sleep',
          'night',
          {'stages': [], 'notes': ''},
          at: start,
          end: end,
        ),
      );
      source.records.add(
        healthRecord('weight', 'ignore', {'grams': 80000}, at: now),
      );
      await importer.checkSleep(now);
      await importer.checkSleep(now);
      expect(source.requested, isNull);
      expect(source.calls, ['sleep', 'sleep']);
      expect((await db.select(db.healthRecords).get()).length, 1);
      expect(container.read(healthImporterProvider).summary!.unchanged, 1);
      source.records[0] = healthRecord(
        'sleep',
        'night',
        {'stages': [], 'notes': 'Corregido'},
        at: start,
        end: end,
        modified: 200,
      );
      await importer.checkSleep(now);
      expect(container.read(healthImporterProvider).summary!.updated, 1);
      source.repeatToken = true;
      await importer.checkSleep(now);
      expect((await db.select(db.healthRecords).get()).length, 1);
      expect(container.read(healthImporterProvider).summary, isNull);
    } finally {
      container.dispose();
    }
  });

  test('v5 upgrade preserves personal, meal and pulse data and leaves unknown historic meal times unknown', () async {
    final dir = await Directory.systemTemp.createTemp('ritmo-v5-');
    final file = File('${dir.path}/fitness.sqlite');
    final raw = sqlite3.open(file.path);
    raw.execute(await File('test/fixtures/schema_v5.sql').readAsString());
    raw.execute(
      "INSERT INTO meal_entries VALUES('m','2024-06-10','Pollo','',650,'Comida','eaten',NULL,1000)",
    );
    raw.execute(
      "INSERT INTO body_measurements VALUES('b','2024-06-10',80000,850,'',1000,1000)",
    );
    raw.execute(
      "INSERT INTO heart_samples VALUES('h','d',120000,1000,0,'hash')",
    );
    raw.execute("INSERT INTO local_metadata VALUES('device_id','keep-device')");
    raw.close();
    final migrated = AppDatabase(NativeDatabase(file));
    try {
      expect(
        (await migrated.select(migrated.mealEntries).get()).single.minuteOfDay,
        isNull,
      );
      expect(
        (await migrated.select(migrated.mealEntries).get())
            .single
            .componentsJson,
        '[]',
      );
      expect(
        (await migrated.select(migrated.bodyMeasurements).get())
            .single
            .weightGrams,
        80000,
      );
      expect(
        (await migrated.select(migrated.heartSamples).get()).single.bpmMilli,
        120000,
      );
      expect(
        (await migrated.select(migrated.localMetadata).get()).single.value,
        'keep-device',
      );
      expect(await migrated.select(migrated.workoutRoutines).get(), isEmpty);
      expect(await migrated.select(migrated.waterEntries).get(), isEmpty);
      expect(
        (await migrated.customSelect('PRAGMA user_version').get())
            .single
            .data
            .values
            .single,
        9,
      );
      expect(
        (await migrated.customSelect('PRAGMA integrity_check').get())
            .single
            .data
            .values
            .single,
        'ok',
      );
      expect(
        await migrated.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    } finally {
      await migrated.close();
      await dir.delete(recursive: true);
    }
  });
}
