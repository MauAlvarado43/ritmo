import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/measurements.dart';
import 'package:fitness_local_first/domain/record_origin.dart';
import 'package:fitness_local_first/features/body/data/body_repository.dart';
import 'package:fitness_local_first/features/settings/data/settings_repository.dart';
import 'package:fitness_local_first/features/settings/domain/personal_settings.dart';
import 'package:fitness_local_first/features/sleep/data/sleep_repository.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/features/health/data/health_repository.dart';
import 'package:fitness_local_first/features/statistics/data/statistics_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

import 'health_test.dart' show healthRecord;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final now = DateTime(2026, 10, 12, 12);
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('profile, dated measurements and sleep survive reopening a real file with stable IDs', () async {
    final directory = await Directory.systemTemp.createTemp('ritmo-personal-');
    final file = File('${directory.path}/personal.sqlite');
    var local = AppDatabase(NativeDatabase(file));
    try {
      expect((await SettingsRepository(local).load()).name, '');
      expect(await local.select(local.personalPreferences).get(), isEmpty);
      await SettingsRepository(local).save(
        const PersonalSettings(
          name: 'Mau',
          goal: 'Entrenar de forma constante',
          heightMm: 1750,
          weeklyWorkouts: 4,
          dailyKcal: 2400,
          sleepTargetMinutes: 480,
          defaultFocus: 'Espalda',
          statsDays: 90,
        ),
      );
      final profile = await SettingsRepository(local).load();
      final bodyId = await BodyRepository(local)
          .save('2024-06-10', weightGrams: 80500, waistMm: 855);
      final sleepId = await SleepRepository(
        local,
        clock: () => now,
      ).save(DateTime(2026, 10, 10, 23), DateTime(2026, 10, 11, 7), quality: 4);
      await local.close();
      local = AppDatabase(NativeDatabase(file));
      final restored = await SettingsRepository(local).load();
      expect(restored.id, profile.id);
      expect(Uuid.isValidUUID(fromString: restored.id!), isTrue);
      expect(restored.dailyKcal, 2400);
      expect(restored.statsDays, 90);
      expect((await BodyRepository(local).watch().first).single.id, bodyId);
      expect(
        (await BodyRepository(local).watch().first).single.day,
        '2024-06-10',
      );
      expect((await SleepRepository(local).watch().first).single.id, sleepId);
      expect(
        (await SleepRepository(local).watch().first).single.durationMs,
        8 * 3600000,
      );
      await SettingsRepository(local)
          .save(const PersonalSettings(name: 'Mauricio'));
      expect((await SettingsRepository(local).load()).id, profile.id);
      expect((await local.select(local.personalPreferences).get()).length, 1);
    } finally {
      await local.close();
      await directory.delete(recursive: true);
    }
  });

  test('measurement edits retain UUID, change calendar date and reject invalid or empty data atomically', () async {
    final repo = BodyRepository(db, clock: () => now);
    final id = await repo.save(
      '2024-06-10',
      weightGrams: 80500,
      waistMm: parseCmMm('85,5'),
    );
    await repo.save('2024-06-11', weightGrams: 80000, id: id);
    final row = (await repo.watch().first).single;
    expect(row.id, id);
    expect(row.day, '2024-06-11');
    expect(row.waistMm, isNull);
    for (final day in ['2024-02-30', '2027-01-01']) {
      await expectLater(
        repo.save(day, weightGrams: 80000),
        throwsA(isA<AppFailure>()),
      );
    }
    await expectLater(repo.save('2024-06-11'), throwsA(isA<AppFailure>()));
    await expectLater(
      repo.save('2024-06-11', waistMm: 100),
      throwsA(isA<AppFailure>()),
    );
    expect((await repo.watch().first).length, 1);
    await repo.remove(id);
    expect(await repo.watch().first, isEmpty);
  });

  test('sleep checks chronology, duplicates and edits without altering the original offsets', () async {
    final repo = SleepRepository(db, clock: () => now);
    final start = DateTime(2026, 10, 10, 23), end = DateTime(2026, 10, 11, 7);
    final id = await repo.save(start, end);
    await expectLater(repo.save(start, end), throwsA(isA<AppFailure>()));
    await expectLater(repo.save(end, start), throwsA(isA<AppFailure>()));
    await expectLater(
      repo.save(start, now.add(const Duration(days: 1))),
      throwsA(isA<AppFailure>()),
    );
    await repo.save(start, end, id: id, quality: 5, notes: 'Descansé bien');
    final row = (await repo.watch().first).single;
    expect(row.id, id);
    expect(row.quality, 5);
    expect(row.startOffset, start.timeZoneOffset.inMinutes);
    expect(row.wakeDay, '2026-10-11');
    await repo.remove(id);
    expect(await repo.watch().first, isEmpty);
  });

  test('sleep summaries merge overlapping sessions and leave unrecorded dates out of averages', () {
    SleepSession s(String id, int a, int b) => SleepSession(
      id: id,
      startMs: DateTime.utc(2026, 10, 11, a).millisecondsSinceEpoch,
      endMs: DateTime.utc(2026, 10, 11, b).millisecondsSinceEpoch,
      startOffset: 0,
      endOffset: 0,
      origin: RecordOrigin.manual,
    );
    final summary = SleepSummary([s('a', 0, 7), s('b', 6, 8), s('c', 14, 15)]);
    expect(summary.averageMs, 9 * 3600000);
    expect(summary.chart.single.day, '2026-10-11');
    expect(summary.chart.single.value, 9);
    expect(SleepSummary([]).averageMs, isNull);
  });

  test('Samsung sleep and weight retain their source and are not replaced by matching manual records', () async {
    final health = HealthRepository(db), at = DateTime(2026, 10, 10, 23);
    final end = at.add(const Duration(hours: 8));
    final job = await health.begin(at, end.add(const Duration(days: 1)), {
      'sleep',
      'weight',
    });
    await health.stage(job, [
      healthRecord('sleep', 'night', {'stages': []}, at: at, end: end),
      healthRecord('weight', 'weight', {'grams': 80500}, at: end),
    ]);
    await health.finish(job);
    await SleepRepository(db, clock: () => now).save(at, end);
    await BodyRepository(
      db,
      clock: () => now,
    ).save('2026-10-11', weightGrams: 80500, waistMm: 855);
    final sleep = await SleepRepository(db).watch().first,
        body = await BodyRepository(db).watch().first;
    expect(sleep.map((s) => s.origin).toSet(), RecordOrigin.values.toSet());
    expect(body.map((s) => s.origin).toSet(), RecordOrigin.values.toSet());
    await SleepRepository(db)
        .remove(sleep.firstWhere((s) => s.origin == RecordOrigin.samsung).id);
    expect((await SleepRepository(db).watch().first).length, 2);
    await health.clearCopies();
    expect(
      (await SleepRepository(db).watch().first).single.origin,
      RecordOrigin.manual,
    );
    expect((await BodyRepository(db).watch().first).single.waistMm, 855);
  });

  test('one chest/back/shoulders session counts each set once and keeps exercise-specific groups', () async {
    final repo = WorkoutRepository(db, clock: () => now);
    final id = await repo.startWorkout(
      'Torso',
      focus: 'Pecho + Espalda + Hombros',
    );
    for (final group in ['Pecho', 'Espalda', 'Hombros']) {
      final e = await repo.addExercise(
        id,
        'Ejercicio de $group',
        muscleGroup: group,
      );
      await repo.addSet(
        e,
        repetitions: 10,
        weightGrams: 20412,
        weightMilliLb: 45000,
      );
    }
    await repo.finishWorkout(id);
    final stats = await StatsRepository(db).load(7, now);
    expect(stats.sessions, 1);
    expect(stats.sets, 3);
    expect(stats.groups, {'Pecho': 1, 'Espalda': 1, 'Hombros': 1});
    expect((await repo.getWorkout(id))!.focus, 'Pecho + Espalda + Hombros');
  });

  test('v4 migrates to v9 without losing health history, meals or installation identity', () async {
    final dir = await Directory.systemTemp.createTemp('ritmo-v4-');
    final file = File('${dir.path}/v4.sqlite');
    final raw = sqlite3.open(file.path);
    raw.execute(await File('test/fixtures/schema_v4.sql').readAsString());
    raw.execute("INSERT INTO local_metadata VALUES('device_id','keep-device')");
    raw.execute(
      "INSERT INTO meal_entries VALUES('meal','2026-10-11','Comida','',650,'Comida','eaten',NULL,1000)",
    );
    raw.execute(
      "INSERT INTO health_records VALUES('health','weight','com.sec.android.app.shealth','w',1000,1000,0,1000,'{}',?,1000,80000,0)",
      ['a' * 64],
    );
    raw.close();
    final migrated = AppDatabase(NativeDatabase(file));
    try {
      expect(
        (await migrated.select(migrated.localMetadata).get()).single.value,
        'keep-device',
      );
      expect(
        (await migrated.select(migrated.healthRecords).get())
            .single
            .metricValue,
        80000,
      );
      expect(
        (await migrated.select(migrated.mealEntries).get()).single.kcal,
        650,
      );
      expect(
        (await migrated.customSelect('PRAGMA user_version').get())
            .single
            .data
            .values
            .single,
        9,
      );
      expect(
        await migrated.select(migrated.personalPreferences).get(),
        isEmpty,
      );
      expect(await migrated.select(migrated.sleepEntries).get(), isEmpty);
      expect(await migrated.select(migrated.bodyMeasurements).get(), isEmpty);
      expect(
        (await migrated.customSelect('PRAGMA integrity_check').get())
            .single
            .data
            .values
            .single,
        'ok',
      );
    } finally {
      await migrated.close();
      await dir.delete(recursive: true);
    }
  });
}
