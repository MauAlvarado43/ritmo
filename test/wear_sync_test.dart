import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/bmi.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/wear/data/wear_repository.dart';
import 'package:fitness_local_first/features/wear/domain/wear_snapshot.dart';

Map<String, dynamic> session({
  int revision = 1,
  bool complete = false,
  bool run = false,
  String? id,
}) {
  final time = DateTime(2026, 10, 13, 10).millisecondsSinceEpoch;
  final e = const Uuid().v4();
  return {
    'version': 2,
    'kind': run ? 'run' : 'workout',
    'session': {
      'id': id ?? const Uuid().v4(),
      'originDeviceId': const Uuid().v4(),
      'title': 'Torso reloj',
      'revision': revision,
      'status': complete ? 'completed' : 'in_progress',
      'startedAtMs': time,
      'createdAtMs': time,
      'updatedAtMs': time + 60000,
      'startedOffsetMinutes': -360,
      'performedOn': '2026-10-13',
      'focus': 'Pecho',
      'elapsedMs': complete ? 60000 : 0,
      'timerStartedAtMs': complete ? null : time,
      'completedAtMs': complete ? time + 60000 : null,
      'distanceMm': 0,
      'exercises': [
        {
          'id': e,
          'name': 'Press',
          'muscleGroup': 'Pecho',
          'position': 0,
          'createdAtMs': time,
          'targetSets': 3,
          'targetReps': 10,
          'defaultMilliLb': 45000,
          'sets': complete
              ? [
                  {
                    'id': const Uuid().v4(),
                    'position': 0,
                    'repetitions': 8,
                    'weightMilliLb': 45000,
                    'weightGrams': 20412,
                    'recordedAtMs': time + 10000,
                  },
                ]
              : [],
        },
      ],
    },
  };
}

WearSnapshot snapshot(Map<String, dynamic> value) {
  final json = jsonEncode(value);
  return WearSnapshot(json, sha256.convert(utf8.encode(json)).toString());
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());
  test('watch offline completion imports once, retransmission after lost ACK is safe', () async {
    final map = session(complete: true),
        transfer = snapshot(map),
        repo = WearRepository(db);
    expect(await repo.accept(transfer), 'applied');
    expect(await repo.accept(transfer), 'applied');
    expect(
      (await WorkoutRepository(db).watchHistory().first).single.setCount,
      1,
    );
    expect((await db.select(db.wearReceipts).get()).single.revision, 1);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
  test('newer cumulative snapshots survive reversed delivery without deleting sets', () async {
    final map = session(), repo = WearRepository(db), old = snapshot(map);
    expect(await repo.accept(old), 'applied');
    final s = map['session'] as Map<String, dynamic>,
        ex = (s['exercises'] as List).single as Map;
    s['revision'] = 3;
    s['status'] = 'completed';
    s['completedAtMs'] = s['updatedAtMs'];
    s['timerStartedAtMs'] = null;
    s['elapsedMs'] = 60000;
    ex['sets'] = [
      {
        'id': const Uuid().v4(),
        'position': 0,
        'repetitions': 10,
        'weightMilliLb': 45000,
        'weightGrams': 20412,
        'recordedAtMs': s['updatedAtMs'],
      },
    ];
    expect(await repo.accept(snapshot(map)), 'applied');
    expect(await repo.accept(old), 'applied');
    final w = (await WorkoutRepository(db).getWorkout(old.id))!;
    expect(w.revision, 3);
    expect(w.setCount, 1);
    expect(w.isCompleted, true);
  });
  test(
    'independent active sessions are retained until local session ends',
    () async {
      final workouts = WorkoutRepository(db), repo = WearRepository(db);
      final local = await workouts.startWorkout('Teléfono');
      final transfer = snapshot(session());
      expect(await repo.accept(transfer), isNull);
      expect(await workouts.activeId(), local);
      expect((await db.select(db.wearReceipts).get()).single.state, 'conflict');
      await workouts.deleteWorkout(local);
      expect(await repo.accept(transfer), 'applied');
      expect(await workouts.activeId(), transfer.id);
      await expectLater(workouts.toggleTimer(transfer.id), throwsException);
    },
  );
  test(
    'explicit conflict discard remains terminal across newer transmissions',
    () async {
      final repo = WearRepository(db);
      await WorkoutRepository(db).startWorkout('Local');
      final map = session(), transfer = snapshot(map);
      await repo.accept(transfer);
      await repo.discard(transfer.id);
      (map['session'] as Map)['revision'] = 2;
      expect(await repo.accept(snapshot(map)), 'discarded');
      expect(await WorkoutRepository(db).getWorkout(transfer.id), isNull);
    },
  );
  test('tombstone never resurrects a watch workout', () async {
    final repo = WearRepository(db),
        map = session(complete: true),
        transfer = snapshot(map);
    await repo.accept(transfer);
    await WorkoutRepository(db).deleteWorkout(transfer.id);
    (map['session'] as Map)['revision'] = 2;
    expect(await repo.accept(snapshot(map)), 'discarded');
    expect(await WorkoutRepository(db).watchHistory().first, isEmpty);
  });
  test('same revision with different data and corrupt hashes never overwrite SQLite', () async {
    final repo = WearRepository(db),
        map = session(complete: true),
        first = snapshot(map);
    await repo.accept(first);
    (map['session'] as Map)['title'] = 'Conflicto';
    await expectLater(repo.accept(snapshot(map)), throwsException);
    expect(() => WearSnapshot(first.payload, '0' * 64), throwsException);
    expect(
      (await WorkoutRepository(db).getWorkout(first.id))!.title,
      'Torso reloj',
    );
  });
  test(
    'unknown version and inconsistent units are rejected before writes',
    () async {
      final map = session(complete: true);
      map['version'] = 3;
      expect(() => snapshot(map), throwsException);
      map['version'] = 2;
      map['session']['exercises'][0]['sets'][0]['weightGrams'] = 100;
      expect(() => snapshot(map), throwsException);
      expect(await db.select(db.workoutSessions).get(), isEmpty);
    },
  );
  test('running saves time and keeps unknown distance at zero', () async {
    final repo = WearRepository(db),
        transfer = snapshot(session(complete: true, run: true));
    expect(await repo.accept(transfer), 'applied');
    expect(await repo.accept(transfer), 'applied');
    final run = (await db.select(db.runSessions).get()).single;
    expect(run.elapsedMs, 60000);
    expect(run.distanceMm, 0);
  });
  test('v7 migration and receipts survive database reopen without lost personal rows', () async {
    final dir = await Directory.systemTemp.createTemp('ritmo-wear-');
    final file = File('${dir.path}/db.sqlite');
    final raw = sqlite3.open(file.path);
    raw.execute(await File('test/fixtures/schema_v7.sql').readAsString());
    raw.execute("INSERT INTO local_metadata VALUES ('device_id','preserved')");
    raw.close();
    var real = AppDatabase(NativeDatabase(file));
    final transfer = snapshot(session(complete: true));
    try {
      await WearRepository(real).accept(transfer);
      await real.close();
      real = AppDatabase(NativeDatabase(file));
      expect(await WearRepository(real).accept(transfer), 'applied');
      expect(
        (await (real.select(
          real.localMetadata,
        )..where((m) => m.key.equals('device_id'))).getSingle()).value,
        'preserved',
      );
      expect(
        (await WorkoutRepository(real).watchHistory().first).single.setCount,
        1,
      );
      expect(
        (await real.customSelect('PRAGMA user_version').get()).single.read<int>(
          'user_version',
        ),
        9,
      );
    } finally {
      await real.close();
      await dir.delete(recursive: true);
    }
  });
  test(
    'BMI requires real height and weight; lb hints accept comma decimals',
    () {
      expect(bodyMassIndex(80000, 1750), closeTo(26.1224, 0.0001));
      expect(bodyMassIndex(null, 1750), isNull);
      expect(bodyMassIndex(80000, null), isNull);
      expect(kgEquivalent('45'), '≈ 20,412 kg');
      expect(kgEquivalent('2,5'), '≈ 1,134 kg');
      expect(kgEquivalent('oops'), 'Equivalencia en kg');
    },
  );
}
