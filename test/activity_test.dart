import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/nutrition/data/nutrition_repository.dart';
import 'package:fitness_local_first/features/pulse/data/pulse_repository.dart';
import 'package:fitness_local_first/features/running/data/running_repository.dart';
import 'package:fitness_local_first/features/statistics/data/statistics_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

void main() {
  late AppDatabase db;
  late WorkoutRepository work;
  late RunningRepository running;
  late NutritionRepository nutrition;
  late PulseRepository pulse;
  late DateTime now;
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() {
    now = DateTime(2026, 10, 12, 8);
    db = AppDatabase(NativeDatabase.memory());
    work = WorkoutRepository(db, clock: () => now);
    running = RunningRepository(db, clock: () => now);
    nutrition = NutritionRepository(db, clock: () => now);
    pulse = PulseRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  test('lb stays exact across saving, editing and reuse; group prevents wrong defaults', () async {
    expect(parseMilliLb('45,125'), 45125);
    expect(milliLbToGrams(100000), 45359);
    expect(gramsToMilliLb(80000), 176370);
    expect(() => parseMilliLb('-2'), throwsA(isA<AppFailure>()));
    final a = await work.startWorkout(
      'Pecho',
      day: DateTime(2026, 10, 9),
      focus: 'Pecho',
    );
    final e = await work.addExercise(
      a,
      ' Press de banca ',
      muscleGroup: 'Pecho',
    );
    final s = await work.addSet(
      e,
      repetitions: 10,
      weightGrams: milliLbToGrams(45125),
      weightMilliLb: 45125,
    );
    expect((await work.lastSet(e))!.loadMilliLb, 45125);
    await work.editSet(s, 9, 47500);
    await work.finishWorkout(a);
    now = now.add(const Duration(days: 1));
    final b = await work.startWorkout('Más pecho');
    final reused = await work.addExercise(
      b,
      'press  de banca',
      muscleGroup: 'Pecho',
    );
    expect((await work.lastSet(reused))!.loadMilliLb, 47500);
    expect((await work.lastSet(reused))!.repetitions, 9);
    final different = await work.addExercise(
      b,
      'Press de banca',
      muscleGroup: 'Hombros',
    );
    expect(await work.lastSet(different), isNull);
    expect((await work.getWorkout(a))!.performedOn, '2026-10-09');
  });

  test(
    'timer persists pause/resume, excludes paused time, and finishes exact',
    () async {
      final id = await work.startWorkout('Tiempo');
      final e = await work.addExercise(id, 'Press');
      await work.addSet(e, repetitions: 1, weightGrams: 0);
      await work.toggleTimer(id);
      now = now.add(const Duration(seconds: 40));
      expect(
        (await work.getWorkout(id))!.elapsedAt(now.millisecondsSinceEpoch),
        40000,
      );
      await work.toggleTimer(id);
      now = now.add(const Duration(minutes: 10));
      expect(
        (await work.getWorkout(id))!.elapsedAt(now.millisecondsSinceEpoch),
        40000,
      );
      await work.toggleTimer(id);
      now = now.add(const Duration(seconds: 20));
      await work.finishWorkout(id);
      final w = (await work.getWorkout(id))!;
      expect(w.elapsedMs, 60000);
      expect(w.timerStartedAtMs, isNull);
    },
  );

  test(
    'discard empty draft frees active slot without deleting its journal',
    () async {
      final id = await work.startWorkout('Accidental');
      await work.discardWorkout(id);
      expect(await work.watchActiveId().first, isNull);
      expect(await work.watchHistory().first, isEmpty);
      expect((await work.getWorkout(id))!.deletedAtMs, isNotNull);
      expect(await work.startWorkout('Nueva'), isNot(id));
      expect((await db.select(db.pendingOperations).get()).length, 3);
    },
  );

  test('GPS filtering rejects jitter, old fixes, inaccurate fixes and teleportation', () {
    const a = GpsFix(19.4326, -99.1332, 4, 100000);
    expect(acceptedGpsDelta(null, a), 0);
    expect(
      acceptedGpsDelta(a, const GpsFix(19.432601, -99.133201, 4, 102000)),
      isNull,
    );
    expect(
      acceptedGpsDelta(a, const GpsFix(19.433, -99.1332, 4, 90000)),
      isNull,
    );
    expect(
      acceptedGpsDelta(a, const GpsFix(19.433, -99.1332, 100, 110000)),
      isNull,
    );
    expect(acceptedGpsDelta(a, const GpsFix(20, -100, 4, 110000)), isNull);
    expect(acceptedGpsDelta(a, const GpsFix(20, -100, 4, 180000)), 0);
    expect(
      acceptedGpsDelta(a, const GpsFix(19.4330, -99.1332, 4, 110000)),
      closeTo(44478, 10),
    );
    expect(parseDistanceMm('5,125'), 5125000);
    expect(() => parseDistanceMm('NaN'), throwsA(isA<AppFailure>()));
  });

  test('GPS checkpoints recover only recorded time and resumed distance keeps prior data', () async {
    final run = await running.startGps();
    now = now.add(const Duration(seconds: 10));
    await running.recordFix(
      run.id,
      GpsFix(19.4, -99.1, 4, now.millisecondsSinceEpoch),
      0,
    );
    now = now.add(const Duration(seconds: 10));
    await running.recordFix(
      run.id,
      GpsFix(19.401, -99.1, 4, now.millisecondsSinceEpoch),
      110000,
    );
    now = now.add(const Duration(hours: 1));
    var restored = await running.pauseRun(run.id, recovery: true);
    expect(restored.elapsedMs, 20000);
    expect(restored.distanceMm, 110000);
    restored = await running.resumeRun(run.id);
    now = now.add(const Duration(seconds: 40));
    await running.finishRun(run.id);
    final finished = await running.getRun(run.id);
    expect(finished.elapsedMs, 60000);
    expect(finished.distanceMm, 110000);
    expect(await running.activeRun(), isNull);
  });

  test('menus are templates; editing does not rewrite consumed meals; planned kcal excluded', () async {
    await nutrition.saveMenu('Pollo', '200 g de pollo + arroz', 650, 'Comida');
    final menu = (await nutrition.watchMenus().first).single;
    await nutrition.saveMeal(
      '2026-10-12',
      menu.name,
      menu.description,
      menu.kcal,
      menu.mealType,
      menuId: menu.id,
    );
    await nutrition.saveMenu(
      'Pollo nuevo',
      'Otra porción',
      800,
      'Comida',
      id: menu.id,
    );
    await nutrition.saveMeal(
      '2026-10-12',
      'Cena planeada',
      '',
      500,
      'Cena',
      eaten: false,
    );
    final entries = await nutrition.watchMeals().first;
    final consumed = entries.singleWhere((m) => m.menuId == menu.id);
    expect(consumed.name, 'Pollo');
    expect(consumed.kcal, 650);
    var stats = await StatsRepository(db).load(7, now);
    expect(stats.kcal, 650);
    expect(stats.foodDays, 1);
    await nutrition.markEaten(
      entries.singleWhere((m) => m.status == 'planned').id,
    );
    stats = await StatsRepository(db).load(7, now);
    expect(stats.kcal, 1150);
    expect(stats.days['kcal']!.length, 1);
  });

  test('stats use completed workouts, exact loads, date range, groups and manual runs', () async {
    final w = await work.startWorkout(
      'Pecho',
      day: DateTime(2026, 10, 10),
      focus: 'Pecho',
    );
    final e = await work.addExercise(w, 'Press', muscleGroup: 'Pecho');
    await work.addSet(
      e,
      repetitions: 10,
      weightGrams: milliLbToGrams(50000),
      weightMilliLb: 50000,
    );
    await work.addSet(
      e,
      repetitions: 8,
      weightGrams: milliLbToGrams(60000),
      weightMilliLb: 60000,
    );
    await work.finishWorkout(w);
    final active = await work.startWorkout('No terminada');
    final activeE = await work.addExercise(
      active,
      'Press',
      muscleGroup: 'Pecho',
    );
    await work.addSet(activeE, repetitions: 1, weightGrams: 0);
    await running.manualRun('2026-10-12', 1800000, 5000000);
    await running.manualRun('2026-09-01', 1800000, 5000000);
    final s = await StatsRepository(db).load(7, now);
    expect(s.sessions, 1);
    expect(s.sets, 2);
    expect(s.km, 5);
    expect(s.groups, {'Pecho': 2});
    expect(s.progress['Press · Pecho']!.single.value, 60);
    expect(
      s.days['series']!.where((v) => v.day == '2026-10-10').single.value,
      2,
    );
  });

  test(
    'pulse is verified, idempotent and rejects a conflicting ID without ACK',
    () async {
      const uuid = Uuid();
      final id = uuid.v4(), device = uuid.v4();
      Map<String, dynamic> envelope(
        int bpm, {
        String? recordId,
        DateTime? measuredAt,
        bool simulated = false,
      }) {
        final json = jsonEncode({
          'version': 1,
          'id': recordId ?? id,
          'deviceId': device,
          'bpmMilli': bpm,
          'measuredAtMs': (measuredAt ?? now).millisecondsSinceEpoch,
          'simulated': simulated,
        });
        return {
          'payloadJson': json,
          'sha256': sha256.convert(utf8.encode(json)).toString(),
        };
      }

      await pulse.importPulse([envelope(72000)]);
      await pulse.importPulse([envelope(72000)]);
      expect((await db.select(db.heartSamples).get()).length, 1);
      expect((await pulse.watchLatestPulse().first)!.bpmMilli, 72000);
      await expectLater(
        pulse.importPulse([envelope(73000)]),
        throwsA(isA<AppFailure>()),
      );
      final corrupt = envelope(72000)..['sha256'] = 'bad';
      await expectLater(
        pulse.importPulse([corrupt]),
        throwsA(isA<AppFailure>()),
      );
      expect((await pulse.watchLatestPulse().first)!.bpmMilli, 72000);
      await pulse.importPulse([
        envelope(80000, recordId: uuid.v4()),
        envelope(200000, recordId: uuid.v4(), simulated: true),
        envelope(
          300000,
          recordId: uuid.v4(),
          measuredAt: now.subtract(const Duration(days: 8)),
        ),
      ]);
      final stats = await StatsRepository(db).load(7, now);
      expect(stats.heartSampleCount, 2);
      expect(stats.heart.single.value, 76);
    },
  );

  test('v2 to v5 retains old grams, operations and calendar date using original offset', () async {
    final directory = await Directory.systemTemp.createTemp('ritmo-v2-');
    final file = File('${directory.path}/old.sqlite');
    final raw = sqlite3.open(file.path);
    raw.execute(await File('test/fixtures/schema_v1.sql').readAsString());
    raw.execute(
      'CREATE TABLE pending_operations (id TEXT NOT NULL PRIMARY KEY, session_id TEXT NOT NULL REFERENCES workout_sessions(id), base_revision INTEGER NOT NULL, revision INTEGER NOT NULL, created_at_ms INTEGER NOT NULL, payload_json TEXT NOT NULL, payload_sha256 TEXT NOT NULL, CHECK(base_revision >= 0 AND revision > base_revision), CHECK(length(payload_sha256) = 64), UNIQUE(session_id, revision))',
    );
    raw.execute('PRAGMA user_version = 2');
    final at = DateTime.utc(2026, 10, 12, 2).millisecondsSinceEpoch;
    raw.execute(
      "INSERT INTO workout_sessions VALUES ('w', 'Old', 'completed', ?, -360, ?, ?, ?, 3, 'phone')",
      [at, at + 100, at, at + 100],
    );
    raw.execute(
      "INSERT INTO session_exercises VALUES ('e', 'w', 'Press', 0, ?)",
      [at],
    );
    raw.execute("INSERT INTO workout_sets VALUES ('s', 'e', 0, 10, 80000, ?)", [
      at,
    ]);
    final payload = '{}', hash = sha256.convert(utf8.encode('{}')).toString();
    raw.execute(
      "INSERT INTO pending_operations VALUES ('op', 'w', 2, 3, ?, ?, ?)",
      [at, payload, hash],
    );
    raw.close();
    final migrated = AppDatabase(NativeDatabase(file));
    try {
      final w = (await WorkoutRepository(migrated).getWorkout('w'))!;
      expect(w.performedOn, '2026-10-11');
      expect(w.exercises.single.sets.single.weightGrams, 80000);
      expect(w.exercises.single.sets.single.loadMilliLb, 176370);
      expect(
        (await migrated.select(migrated.pendingOperations).get())
            .single
            .payloadSha256,
        hash,
      );
      expect(
        await migrated.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    } finally {
      await migrated.close();
      await directory.delete(recursive: true);
    }
  });
}
