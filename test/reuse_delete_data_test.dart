import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart'
    hide RoutineExercise;
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/running/data/running_repository.dart';
import 'package:fitness_local_first/features/running/application/providers.dart';
import 'package:fitness_local_first/features/running/application/run_tracker.dart';
import 'package:fitness_local_first/features/pulse/data/pulse_repository.dart';
import 'package:fitness_local_first/features/statistics/data/statistics_repository.dart';

Map<String, dynamic> sample(int time) {
  final payload = jsonEncode({
    'version': 1,
    'id': const Uuid().v4(),
    'deviceId': const Uuid().v4(),
    'bpmMilli': 120000,
    'measuredAtMs': time,
    'simulated': false,
  });
  return {
    'payloadJson': payload,
    'sha256': sha256.convert(utf8.encode(payload)).toString(),
  };
}

class DeleteGps implements GpsSource {
  bool canceled = false;
  late final controller = StreamController<GpsFix>(
    onCancel: () => canceled = true,
  );
  @override
  Future<void> authorize() async {}
  @override
  Stream<GpsFix> fixes() => controller.stream;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DateTime now;
  late WorkoutRepository workouts;
  late RoutineRepository routines;
  late RunningRepository runs;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    now = DateTime(2026, 10, 12, 12);
    workouts = WorkoutRepository(db, clock: () => now);
    routines = RoutineRepository(db, workouts, clock: () => now);
    runs = RunningRepository(db, clock: () => now);
  });
  tearDown(() => db.close());
  const plans = [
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
  ];

  test('reuse copies a plan into independent dated sessions and retains defaults after deleting one', () async {
    final planId = await routines.save('Torso', plans);
    final a = await routines.start(planId, now);
    var first = (await workouts.getWorkout(a))!;
    expect(first.exercises.map((e) => e.defaultMilliLb), [45000, 60000]);
    expect(first.setCount, 0);
    await workouts.addSet(
      first.exercises.last.id,
      repetitions: 11,
      weightGrams: milliLbToGrams(60000),
      weightMilliLb: 60000,
    );
    await workouts.finishWorkout(a);
    now = now.add(const Duration(days: 1));
    final b = await routines.start(planId, now);
    final second = (await workouts.getWorkout(b))!;
    expect(a, isNot(b));
    expect(second.performedOn, dateKey(now));
    expect(second.exercises.first.id, isNot(first.exercises.first.id));
    expect(second.setCount, 0);
    expect(second.timerStartedAtMs, isNotNull);
    expect(await routines.start(planId, now), b);
    await workouts.deleteWorkout(a);
    expect((await routines.get(planId)).exercises.length, 2);
    expect(await workouts.lastSet(second.exercises.last.id), isNull);
    expect((await workouts.getWorkout(b))!.deletedAtMs, isNull);
    expect((await routines.get(planId)).exercises.last.milliLb, 60000);
  });

  test('active conflict is explicit and replacement can only delete an empty session', () async {
    final id = await routines.save('Torso', plans);
    final empty = await workouts.startWorkout('Borrador');
    await expectLater(routines.start(id, now), throwsA(isA<AppFailure>()));
    await expectLater(
      routines.start(id, now, replaceEmptySessionId: 'stale-draft'),
      throwsA(isA<AppFailure>()),
    );
    expect(await workouts.activeId(), empty);
    final active = await routines.start(id, now, replaceEmptySessionId: empty);
    expect(active, isNot(empty));
    expect((await workouts.getWorkout(empty))!.deletedAtMs, isNotNull);
    final exercise = (await workouts.getWorkout(active))!.exercises.first;
    await workouts.addSet(exercise.id, repetitions: 10, weightGrams: 20000);
    final other = await routines.save('Otra rutina', plans.reversed.toList());
    await expectLater(
      routines.start(other, now, replaceEmptySessionId: active),
      throwsA(isA<AppFailure>()),
    );
    expect(await workouts.activeId(), active);
    expect((await workouts.getWorkout(active))!.setCount, 1);
    await expectLater(
      routines.start(id, now.add(const Duration(days: 1))),
      throwsA(isA<AppFailure>()),
    );
  });

  test('completed deletion is idempotent, journaled, reactive and masks late activity pulse', () async {
    final pulse = PulseRepository(db, clock: () => now),
        stats = StatsRepository(db);
    final id = await workouts.startWorkout('Prueba');
    final exercise = await workouts.addExercise(
      id,
      'Press',
      muscleGroup: 'Pecho',
    );
    await workouts.toggleTimer(id);
    await pulse.setActivity('workout', id);
    final original = sample(
      now.add(const Duration(seconds: 1)).millisecondsSinceEpoch,
    );
    now = now.add(const Duration(seconds: 5));
    await pulse.importPulse([original]);
    await workouts.addSet(
      exercise,
      repetitions: 10,
      weightGrams: milliLbToGrams(45000),
      weightMilliLb: 45000,
    );
    await workouts.finishWorkout(id);
    expect((await stats.load(7, now)).sets, 1);
    expect((await stats.load(7, now)).heartSampleCount, 1);
    final stream = StreamIterator(workouts.watchHistory());
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.single.id, id);
    await workouts.deleteWorkout(id);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isEmpty);
    await stream.cancel();
    final count = (await db.select(db.pendingOperations).get()).length;
    await workouts.deleteWorkout(id);
    expect((await db.select(db.pendingOperations).get()).length, count);
    final op = (await db.select(db.pendingOperations).get()).last;
    expect(jsonDecode(op.payloadJson)['session']['deletedAtMs'], isNotNull);
    expect(
      op.payloadSha256,
      sha256.convert(utf8.encode(op.payloadJson)).toString(),
    );
    expect((await stats.load(7, now)).sessions, 0);
    expect((await stats.load(7, now)).progress, isEmpty);
    await pulse.importPulse([
      original,
      sample(now.subtract(const Duration(seconds: 2)).millisecondsSinceEpoch),
    ]);
    expect((await db.select(db.heartSamples).get()).length, 2);
    expect((await stats.load(7, now)).heartSampleCount, 0);
    expect(await pulse.watchActivity('workout', id).first, isEmpty);
    await pulse.setActivity('workout', id);
    expect((await db.select(db.pulseWindows).get()).single.endAtMs, isNotNull);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('run deletion frees active slot, ignores late GPS writes and excludes stats', () async {
    final manual = await runs.manualRun(dateKey(now), 1800000, 5000000);
    expect((await StatsRepository(db).load(7, now)).km, 5);
    await runs.remove(manual);
    await runs.remove(manual);
    expect(await runs.watchRuns().first, isEmpty);
    expect((await StatsRepository(db).load(7, now)).km, 0);
    final gps = await runs.startGps();
    await PulseRepository(db, clock: () => now).setActivity('run', gps.id);
    now = now.add(const Duration(seconds: 20));
    await runs.remove(gps.id);
    expect(await runs.activeRun(), isNull);
    expect((await runs.getRun(gps.id)).timerStartedAtMs, isNull);
    expect((await runs.getRun(gps.id)).elapsedMs, 20000);
    await runs.recordFix(
      gps.id,
      GpsFix(19.4, -99.1, 4, now.millisecondsSinceEpoch),
      10000,
    );
    await runs.checkpoint(gps.id);
    await expectLater(runs.resumeRun(gps.id), throwsA(isA<AppFailure>()));
    expect(await db.select(db.runPoints).get(), isEmpty);
    expect((await db.select(db.pulseWindows).get()).single.endAtMs, isNotNull);
    expect((await runs.startGps()).id, isNot(gps.id));
  });

  test('tracker cancels GPS on deletion and leaves another running activity intact', () async {
    final gps = DeleteGps();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        gpsSourceProvider.overrideWithValue(gps),
        runningRepositoryProvider.overrideWithValue(runs),
      ],
    );
    try {
      final tracker = container.read(runTrackerProvider.notifier);
      for (var i = 0; i < 100 && container.read(runTrackerProvider).busy; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      await tracker.play();
      final active = container.read(runTrackerProvider).run!;
      final manual = await runs.manualRun(dateKey(now), 1000, 10000);
      await tracker.remove(manual);
      expect(container.read(runTrackerProvider).run!.id, active.id);
      expect(gps.canceled, false);
      await tracker.remove(active.id);
      expect(gps.canceled, true);
      expect(container.read(runTrackerProvider).run, isNull);
      expect(await runs.activeRun(), isNull);
    } finally {
      container.dispose();
      await gps.controller.close();
    }
  });

  test('v6 upgrade preserves routine snapshots, active runs and points without creating reminders', () async {
    final dir = await Directory.systemTemp.createTemp('ritmo-v6-');
    final databaseFile = File('${dir.path}/fitness.sqlite');
    final raw = sqlite3.open(databaseFile.path);
    raw.execute(await File('test/fixtures/schema_v6.sql').readAsString());
    raw.execute(
      "INSERT INTO run_sessions VALUES('run','2026-10-12','gps','running',0,1000,12000,1000,2000)",
    );
    raw.execute(
      "INSERT INTO run_points VALUES('point','run',19.4,-99.1,4,1500,12000)",
    );
    raw.execute(
      "INSERT INTO workout_routines VALUES('plan','Torso',1000,1000)",
    );
    raw.execute(
      "INSERT INTO routine_exercises VALUES('exercise','plan','Press','Pecho',0,3,10,45000)",
    );
    raw.execute("INSERT INTO local_metadata VALUES('device_id','keep-device')");
    raw.close();
    var migrated = AppDatabase(NativeDatabase(databaseFile));
    try {
      expect(
        (await migrated.select(migrated.runSessions).get()).single.deletedAtMs,
        isNull,
      );
      expect(
        (await migrated.select(migrated.runPoints).get()).single.id,
        'point',
      );
      expect(
        (await RoutineRepository(
          migrated,
          WorkoutRepository(migrated),
        ).get('plan')).exercises.single.milliLb,
        45000,
      );
      expect(await migrated.select(migrated.localReminders).get(), isEmpty);
      await RunningRepository(migrated).remove('run');
      await migrated.close();
      migrated = AppDatabase(NativeDatabase(databaseFile));
      expect(await RunningRepository(migrated).watchRuns().first, isEmpty);
      expect(
        (await migrated.select(migrated.localMetadata).get()).single.value,
        'keep-device',
      );
      expect(
        (await migrated.customSelect('PRAGMA user_version').get()).single
            .read<int>('user_version'),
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
