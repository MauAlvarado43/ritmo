import 'package:fitness_local_first/features/running/data/running_repository.dart';
import 'package:fitness_local_first/domain/running.dart';

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/workouts/data/training_guide_repository.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart'
    as domain;
import 'package:fitness_local_first/features/home/domain/daily_summary.dart';
import 'package:fitness_local_first/features/wear/data/wear_daily_repository.dart';
import 'package:fitness_local_first/features/wear/domain/wear_daily_record.dart';
import 'package:fitness_local_first/features/wear/data/wear_control_repository.dart';
import 'package:fitness_local_first/features/wear/data/wear_repository.dart';
import 'package:fitness_local_first/features/wear/domain/wear_snapshot.dart';

String hash(String s) => sha256.convert(utf8.encode(s)).toString();
void main() {
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());
  Future<String> start() async {
    final repo = RoutineRepository(db, WorkoutRepository(db));
    final id = await repo.save('Torso', [
      const domain.RoutineExercise(
        name: 'Press',
        group: 'Pecho',
        sets: 2,
        reps: 10,
        milliLb: 45000,
      ),
      const domain.RoutineExercise(
        name: 'Remo',
        group: 'Espalda',
        sets: 1,
        reps: 12,
        milliLb: 60000,
      ),
    ]);
    return repo.start(id, DateTime.now());
  }

  test('choose any exercise, reuse real values, persist phases, and reject double save', () async {
    final id = await start(),
        repo = WorkoutRepository(db),
        guide = TrainingGuideRepository(db);
    var w = (await repo.getWorkout(id))!;
    expect((await guide.get(id)).phase, 'pick');
    expect(w.setCount, 0);
    final e = w.exercises.last;
    await guide.choose(id, e.id);
    expect((await guide.get(id)).milliLb, 60000);
    await guide.saveSet(id, 12, 62000);
    w = (await repo.getWorkout(id))!;
    expect(w.exercises.first.sets, isEmpty);
    expect(w.exercises.last.sets.single.loadMilliLb, 62000);
    expect((await guide.get(id)).phase, 'done');
    await expectLater(guide.saveSet(id, 12, 62000), throwsA(isNotNull));
    expect((await repo.getWorkout(id))!.setCount, 1);
    await guide.choose(id, e.id, extra: true);
    expect((await guide.get(id)).milliLb, 62000);
    await guide.saveSet(id, 12, 62000);
    expect((await repo.getWorkout(id))!.setCount, 2);
    await guide.picker(id);
    expect((await guide.get(id)).selectedId, null);
    final stored = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals('exercise-windows:$id'))).getSingle();
    expect(jsonDecode(stored.value), isNotEmpty);
  });
  test(
    'performance excludes extra sets and does not treat runs as routine goals',
    () async {
      final id = await start(),
          repo = WorkoutRepository(db),
          g = TrainingGuideRepository(db);
      var w = (await repo.getWorkout(id))!;
      await g.choose(id, w.exercises.last.id);
      await g.saveSet(id, 12, 60000);
      expect(performanceScore([(await repo.getWorkout(id))!]), 38);
      await g.choose(id, w.exercises.last.id, extra: true);
      await g.saveSet(id, 100, 60000);
      expect(performanceScore([(await repo.getWorkout(id))!]), 38);
      expect(performanceScore([]), null);
    },
  );
  test(
    'watch daily retries are idempotent and never resurrect a deleted record',
    () async {
      final id = const Uuid().v4(), device = const Uuid().v4();
      final json = jsonEncode({
        'version': 1,
        'kind': 'daily',
        'entry': {
          'id': id,
          'originDeviceId': device,
          'type': 'water',
          'performedOn': '2026-10-13',
          'recordedAtMs': 1791936000000,
          'minuteOfDay': 600,
          'data': {'amountMl': 250},
        },
      });
      final r = WearDailyRecord(json, hash(json)),
          repo = WearDailyRepository(db);
      expect(await repo.accept(r), 'applied');
      expect(await repo.accept(r), 'applied');
      expect((await db.select(db.waterEntries).get()).length, 1);
      await (db.delete(db.waterEntries)..where((w) => w.id.equals(id))).go();
      expect(await repo.accept(r), 'applied');
      expect(await db.select(db.waterEntries).get(), isEmpty);
      final conflict = json.replaceFirst('250', '500');
      await expectLater(
        repo.accept(WearDailyRecord(conflict, hash(conflict))),
        throwsA(isNotNull),
      );
    },
  );
  test('handoff grants a single writer, rejects stale snapshots, and keeps IDs and series', () async {
    final id = await start(),
        controls = WearControlRepository(db),
        repo = WorkoutRepository(db),
        watch = const Uuid().v4();
    final request = jsonEncode({
      'version': 1,
      'kind': 'control',
      'action': 'take-watch',
      'id': const Uuid().v4(),
      'activityId': id,
      'originDeviceId': watch,
      'ownerGeneration': 0,
    });
    expect(await controls.acceptRequest(request, hash(request)), 'applied');
    expect(await controls.acceptRequest(request, hash(request)), 'applied');
    await expectLater(repo.toggleTimer(id), throwsA(isNotNull));
    final grant = jsonDecode(
          jsonEncode(await controls.phoneSession()),
        ) as Map<String, dynamic>,
        s = grant['session'] as Map<String, dynamic>;
    expect(s['owner'], 'watch');
    expect(s['ownerGeneration'], 1);
    final e = (s['exercises'] as List).first as Map<String, dynamic>;
    final at = (s['updatedAtMs'] as int) + 1000;
    s['revision'] = (s['revision'] as int) + 1;
    s['updatedAtMs'] = at;
    e['sets'] = [
      {
        'id': const Uuid().v4(),
        'position': 0,
        'repetitions': 10,
        'weightMilliLb': 45000,
        'weightGrams': milliLbToGrams(45000),
        'recordedAtMs': at,
      },
    ];
    var json = jsonEncode(grant);
    expect(
      await WearRepository(db).accept(WearSnapshot(json, hash(json))),
      'applied',
    );
    expect((await repo.getWorkout(id))!.setCount, 1);
    await controls.requestPhone(id);
    expect(await controls.pendingPhoneHandoff(id), isNotNull);
    s['owner'] = 'phone';
    s['ownerGeneration'] = 2;
    s['writerDeviceId'] = await controls.device();
    s['revision'] = (s['revision'] as int) + 1;
    s['updatedAtMs'] = at + 1000;
    json = jsonEncode(grant);
    expect(
      await WearRepository(db).accept(WearSnapshot(json, hash(json))),
      'applied',
    );
    await repo.toggleTimer(id);
    expect(await controls.pendingPhoneHandoff(id), null);
    final old = jsonDecode(json) as Map<String, dynamic>;
    old['session']['owner'] = 'watch';
    old['session']['ownerGeneration'] = 1;
    old['session']['writerDeviceId'] = watch;
    old['session']['exercises'][0]['sets'] = [];
    final stale = jsonEncode(old);
    expect(
      await WearRepository(db).accept(WearSnapshot(stale, hash(stale))),
      'applied',
    );
    expect((await repo.getWorkout(id))!.setCount, 1);
  });
  test('running handoff retains distance, rejects concurrent GPS edits and unauthorised return', () async {
    final running = RunningRepository(db),
        control = WearControlRepository(db),
        wear = WearRepository(db);
    final run = await running.startGps(), watch = const Uuid().v4();
    await running.recordFix(
      run.id,
      GpsFix(19, -99, 5, DateTime.now().millisecondsSinceEpoch),
      15000,
    );
    final request = jsonEncode({
      'version': 1,
      'kind': 'control',
      'action': 'take-watch',
      'id': const Uuid().v4(),
      'activityId': run.id,
      'originDeviceId': watch,
      'ownerGeneration': 0,
    });
    expect(await control.acceptRequest(request, hash(request)), 'applied');
    await expectLater(running.pauseRun(run.id), throwsA(isNotNull));
    await expectLater(running.startGps(), throwsA(isNotNull));
    final envelope = jsonDecode(
      jsonEncode(await control.phoneSession()),
    ) as Map<String, dynamic>;
    var s = envelope['session'] as Map<String, dynamic>;
    expect(s['distanceMm'], 15000);
    s['revision'] = (s['revision'] as int) + 1;
    s['updatedAtMs'] = (s['updatedAtMs'] as int) + 1000;
    s['owner'] = 'phone';
    s['ownerGeneration'] = 2;
    s['writerDeviceId'] = await control.device();
    var json = jsonEncode(envelope);
    await expectLater(
      wear.accept(WearSnapshot(json, hash(json))),
      throwsA(isNotNull),
    );
    await control.requestPhone(run.id);
    expect(await wear.accept(WearSnapshot(json, hash(json))), 'applied');
    expect((await running.getRun(run.id)).distanceMm, 15000);
    await running.pauseRun(run.id);
    expect(await running.activeRun(), isNotNull);
    final row1 = (await db.select(db.localMetadata).get())
        .where((m) => m.key == 'run-wire:${run.id}')
        .first;
    await control.phoneSession();
    final row2 = (await db.select(db.localMetadata).get())
        .where((m) => m.key == 'run-wire:${run.id}')
        .first;
    await control.phoneSession();
    final row3 = (await db.select(db.localMetadata).get())
        .where((m) => m.key == 'run-wire:${run.id}')
        .first;
    expect(row3.value, row2.value);
    expect(row1.value, isNotEmpty);
  });
  test('v8 migration preserves old measurements and leaves their unknown time null', () async {
    final dir = await Directory.systemTemp.createTemp('ritmo-v8-'),
        file = File('${dir.path}/test.sqlite');
    final raw = sqlite3.open(file.path);
    raw.execute(await File('test/fixtures/schema_v8.sql').readAsString());
    raw.execute(
      "INSERT INTO body_measurements VALUES ('old','2026-10-12',80000,NULL,'legacy',1,1)",
    );
    raw.close();
    await db.close();
    final migrated = AppDatabase(NativeDatabase(file));
    try {
      final row =
          (await migrated.select(migrated.bodyMeasurements).get()).single;
      expect(row.id, 'old');
      expect(row.weightGrams, 80000);
      expect(row.waistMm, null);
      expect(row.minuteOfDay, null);
      expect(migrated.schemaVersion, 9);
    } finally {
      await migrated.close();
      await dir.delete(recursive: true);
    }
  });
}
