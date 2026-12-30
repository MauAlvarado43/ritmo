import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:fitness_local_first/core/format.dart';
import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/devices/devices.dart';
import 'package:fitness_local_first/local/backup.dart';
import 'package:fitness_local_first/local/old_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support.dart';

final day = DateTime(2026, 11, 20, 18), ms = day.millisecondsSinceEpoch;

/// A database as Ritmo 0.8.2 left it (schema 9), with a bit of everything. `folder` keeps its write-ahead log open.
Future<(File, Database)> oldDatabase() async {
  final dir = await Directory.systemTemp.createTemp('ritmo'),
      f = File('${dir.path}/fitness.sqlite'),
      db = await databaseFactory.openDatabase(
        f.path,
        options: OpenDatabaseOptions(singleInstance: false),
      );
  await db.rawQuery('pragma journal_mode = wal');
  for (final s in (await File('test/fixtures/schema_v8.sql').readAsString()).split(';\n')) {
    if (s.trim().isNotEmpty) await db.execute(s);
  }
  await db.execute('alter table body_measurements add column minute_of_day integer');
  Future<void> put(String t, Map<String, Object?> v) => db.insert(t, v);
  final hash = '${sha256.convert([1])}';
  await put('personal_preferences', {
    'id': 'p',
    'name': 'Mau',
    'goal': 'Fuerza',
    'height_mm': 1755,
    'weekly_workouts': 5,
    'daily_kcal': 2500,
    'sleep_target_minutes': 450,
    'default_focus': 'General',
    'stats_days': 30,
    'created_at_ms': ms,
    'updated_at_ms': ms,
  });
  await put('workout_routines', {
    'id': 'r1',
    'name': 'Empuje',
    'created_at_ms': ms,
    'updated_at_ms': ms,
  });
  await put('routine_exercises', {
    'id': 're2',
    'routine_id': 'r1',
    'name': 'Press raro de Mau',
    'muscle_group': 'Hombros',
    'position': 1,
    'target_sets': 3,
    'target_reps': 12,
    'default_milli_lb': 0,
  });
  await put('routine_exercises', {
    'id': 're1',
    'routine_id': 'r1',
    'name': 'Press banca',
    'muscle_group': 'Pecho',
    'position': 0,
    'target_sets': 4,
    'target_reps': 8,
    'default_milli_lb': 135000,
  });
  Map<String, Object?> session(
    String id, {
    String on = '2026-11-20',
    int? gone,
    String status = 'completed',
  }) => {
    'id': id,
    'title': 'Empuje',
    'status': status,
    'started_at_ms': ms,
    'started_offset_minutes': -360,
    'completed_at_ms': status == 'completed' ? ms + 3600000 : null,
    'created_at_ms': ms,
    'updated_at_ms': ms + 3600000,
    'revision': 1,
    'origin_device_id': 'd',
    'performed_on': on,
    'elapsed_ms': 3000000,
    'deleted_at_ms': gone,
    'routine_id': 'r1',
  };
  await put('workout_sessions', session('w1'));
  await put('workout_sessions', session('w2', on: '2026-11-05'));
  await put('workout_sessions', session('borrada', gone: ms));
  await put('workout_sessions', session('vacia'));
  for (final (e, w, name, group) in [
    ('e1', 'w1', 'press  BANCA', 'Pecho'),
    ('e2', 'w1', 'Press raro de Mau', 'Hombros'),
    ('e3', 'w2', 'Press de banca', 'Pecho'),
    ('e4', 'borrada', 'Press de banca', 'Pecho'),
  ]) {
    await put('session_exercises', {
      'id': e,
      'session_id': w,
      'name': name,
      'position': e == 'e2' ? 1 : 0,
      'created_at_ms': ms,
      'muscle_group': group,
    });
  }
  for (final (s, e, grams, lb) in [
    ('s1', 'e1', 61235, 135000),
    ('s2', 'e1', 45359, null),
    ('s3', 'e2', 0, 0),
    ('s4', 'e3', 0, 125000),
    ('s5', 'e4', 0, 125000),
  ]) {
    await put('workout_sets', {
      'id': s,
      'exercise_id': e,
      'position': s == 's2' ? 1 : 0,
      'repetitions': 8,
      'weight_grams': grams,
      'recorded_at_ms': ms + 600000,
      'weight_milli_lb': lb,
    });
  }
  await put('wear_receipts', {
    'id': 'w1',
    'revision': 1,
    'payload_json': '{}',
    'sha256': hash,
    'state': 'ok',
    'kind': 'workout',
  });
  await put('pulse_windows', {
    'id': 'pw',
    'activity_id': 'w1',
    'activity_kind': 'workout',
    'start_at_ms': ms,
    'end_at_ms': ms + 60000,
  });
  for (final (i, bpm, sim) in [
    (0, 100000, 0),
    (10, 140000, 0),
    (20, 160000, 0),
    (30, 999000, 1),
    (90, 200000, 0),
  ]) {
    await put('heart_samples', {
      'id': 'h$i',
      'device_id': 'd',
      'bpm_milli': bpm == 999000 ? 399000 : bpm,
      'measured_at_ms': ms + i * 1000,
      'simulated': sim,
      'payload_sha256': hash,
    });
  }
  await put('run_sessions', {
    'id': 'c1',
    'performed_on': '2026-11-20',
    'source': 'gps',
    'status': 'completed',
    'elapsed_ms': 1500000,
    'distance_mm': 5000000,
    'created_at_ms': ms,
    'checkpoint_at_ms': ms,
  });
  await put('run_points', {
    'id': 'q1',
    'run_id': 'c1',
    'latitude': 25.6,
    'longitude': -100.3,
    'accuracy': 5.0,
    'measured_at_ms': ms,
    'delta_mm': 0,
  });
  await put('foods', {
    'id': 'f1',
    'name': 'Huevo',
    'serving': '1 pza',
    'kcal': 80,
    'updated_at_ms': ms,
  });
  await put('foods', {
    'id': 'f2',
    'name': 'Avena de Mau',
    'serving': '60 g',
    'kcal': 230,
    'protein_milli_g': 8500,
    'updated_at_ms': ms,
  });
  final part = jsonEncode([
    {
      'version': 1,
      'foodId': 'f2',
      'name': 'Avena de Mau',
      'serving': '60 g',
      'kcalPerServing': 230,
      'quantityMilli': 1500,
      'proteinMilliG': 8500,
      'carbsMilliG': null,
      'fatMilliG': null,
    },
  ]);
  await put('meal_entries', {
    'id': 'm1',
    'performed_on': '2026-11-20',
    'name': 'Avena',
    'description': '',
    'kcal': 345,
    'meal_type': 'Desayuno',
    'status': 'eaten',
    'created_at_ms': ms,
    'minute_of_day': 485,
    'components_json': part,
  });
  await put('meal_entries', {
    'id': 'm2',
    'performed_on': '2026-11-20',
    'name': 'Tacos',
    'description': '',
    'kcal': 600,
    'meal_type': 'Snack',
    'status': 'eaten',
    'created_at_ms': ms,
    'components_json': '[]',
  });
  await put('meal_entries', {
    'id': 'm3',
    'performed_on': '2026-11-21',
    'name': 'Plan',
    'description': '',
    'kcal': 600,
    'meal_type': 'Cena',
    'status': 'planned',
    'created_at_ms': ms,
  });
  await put('meal_menus', {
    'id': 'mm',
    'name': 'Desayuno fuerte',
    'description': '',
    'kcal': 345,
    'meal_type': 'Desayuno',
    'updated_at_ms': ms,
    'components_json': part,
  });
  await put('water_entries', {
    'id': 'a1',
    'performed_on': '2026-11-20',
    'minute_of_day': 600,
    'amount_ml': 500,
    'created_at_ms': ms,
  });
  await put('body_measurements', {
    'id': 'b1',
    'performed_on': '2026-11-20',
    'weight_grams': 80450,
    'waist_mm': 865,
    'notes': '',
    'created_at_ms': ms,
    'updated_at_ms': ms,
  });
  Future<void> health(String kind, String ext, Map data, [int plus = 0]) => put('health_records', {
    'id': 'x$kind$ext',
    'kind': kind,
    'source_package': 'samsung',
    'external_id': ext,
    'start_at_ms': ms + plus,
    'end_at_ms': ms + plus + 1000,
    'offset_minutes': -360,
    'source_modified_at_ms': ms,
    'payload_json': jsonEncode({'version': 1, 'data': data}),
    'payload_sha256': hash,
    'imported_at_ms': ms,
  });
  await health('sleep', 'noche', {
    'stages': [
      {'startMs': 0, 'endMs': 3600000, 'stage': 4},
      {'startMs': 3600000, 'endMs': 5400000, 'stage': 5},
      {'startMs': 5400000, 'endMs': 5430000, 'stage': 1},
    ],
  });
  await health('steps', 'steps-day:2026-11-20', {'count': 9000, 'day': '2026-11-20'});
  await health('weight', 'peso', {'grams': 80100});
  await health('weight', 'peso2', {'grams': 79900}, 86400000);
  await put('local_reminders', {
    'id': 'water',
    'enabled': 1,
    'minute_of_day': 720,
    'updated_at_ms': ms,
  });
  return (f, db);
}

void main() {
  prepare();
  late Store s;
  late File old;
  late Database open;
  setUp(() async {
    s = store = await openStore(signedIn: false);
    (old, open) = await oldDatabase();
  });
  tearDown(() => open.close());

  test('brings everything, also what was only in the write-ahead log', () async {
    final before = sha256.convert(await old.readAsBytes()), n = await importOldDatabase(old, s);
    expect(n, {
      'rutinas': 1,
      'ejercicios propios': 1,
      'entrenamientos': 2,
      'series': 4,
      'carreras': 1,
      'alimentos': 1,
      'menús': 1,
      'comidas': 2,
      'registros de agua': 1,
      'medidas': 2,
      'noches': 1,
      'días de pasos': 1,
    });
    expect(sha256.convert(await old.readAsBytes()), before, reason: 'the original is not touched');

    final r = s.myRoutines.single,
        bench = s.catalog.firstWhere((e) => e['slug'] == 'barbell-bench-press');
    expect([for (final i in r['items']) i['name']], ['Press de banca', 'Press raro de Mau']);
    expect(
      r['items'][0],
      allOf(
        containsPair('exercise_id', bench['id']),
        containsPair('weight_lb', 135),
        containsPair('sets', 4),
        containsPair('reps', 8),
      ),
    );
    expect(s.exercise(r['items'][1]['exercise_id'])!['muscles'], ['deltoids']);

    final w = s.get('workouts', 'w1')!;
    expect(
      [w['source'], w['seconds'], w['avg_hr'], w['max_hr'], (w['hr'] as List).length],
      ['watch', 3000, 133, 160, 3],
    );
    expect([for (final x in s.setsOf('w1')) x['weight_lb']], [135, 100, null]);
    expect(iso(at(s.get('workouts', 'w2')!['started_at'])), '2026-11-05');
    expect(iso(at(s.setsOf('w2').single['done_at'])), '2026-11-05');
    expect(s.get('workouts', 'borrada'), isNull);
    expect(s.get('workouts', 'vacia'), isNull);
    expect(s.lastSets(bench['id']).first['workout_id'], 'w1');

    expect(
      s.mealsOn(DateTime(2026, 11, 20)).map((m) => [m['time'], m['name'], m['kcal'], m['protein']]),
      [
        ['08:05', 'Desayuno', 345, 12.75],
        ['17:30', 'Colación', 600, 0],
      ],
    );
    expect(s.list('foods').where((f) => f['name'] == 'Huevo'), hasLength(1));
    expect(s.list('foods').firstWhere((f) => f['name'] == 'Desayuno fuerte')['protein'], 12.75);
    expect(s.series('weight_kg').map((p) => p.$2), [80.5, 79.9]);
    expect(s.latest('waist'), 86.5);
    expect(s.nights.single['stages'], [
      ['light', 60],
      ['deep', 30],
    ]);
    expect(
      s.nights.single['id'],
      Devices.idOf('sleep', 'noche'),
      reason: 'reading Samsung again does not repeat it',
    );
    expect(s.stepsOn(DateTime(2026, 11, 20)), 9000);
    expect(
      [
        s.user['name'],
        s.user['height_cm'],
        s.goals['weekly_workouts'],
        s.goals['kcal'],
        s.goals['sleep_min'],
        s.goals['protein'],
      ],
      ['Mau', 175.5, 5, 2500, 450, 130],
    );
    expect(s.value<Map>('reminders'), {
      'water': {'on': true, 'minute': 720},
    });
  });

  test('bringing it twice does not repeat what has an id', () async {
    await importOldDatabase(old, s);
    final n = {
      for (final k in [
        'workouts',
        'sets',
        'meals',
        'measurements',
        'routines',
        'exercises',
        'foods',
      ])
        k: s.list(k).length,
    };
    await importOldDatabase(old, s);
    expect({for (final k in n.keys) k: s.list(k).length}, n);
  });

  test('a backup restores everything on another phone, videos too', () async {
    await importOldDatabase(old, s);
    final clip = File('${s.files.path}/grabado.mp4')..writeAsBytesSync([1, 2, 3]);
    await s.saveExercise(
      {
        'name': 'Grabado',
        'muscles': ['chest'],
      },
      clip: (path: clip.path, start: 0, end: 2),
    );
    final file = await writeBackup(await Directory.systemTemp.createTemp('b')),
        sets = s.list('sets').length;
    s = store = await openStore(signedIn: false);
    expect(s.list('workouts'), isEmpty);
    await restoreFrom(file);
    expect([s.list('workouts').length, s.list('sets').length, s.user['name']], [2, sets, 'Mau']);
    final e = s.list('exercises').firstWhere((e) => e['name'] == 'Grabado');
    expect(File(e['file']).readAsBytesSync(), [1, 2, 3]);
    expect(e['file'], startsWith(s.files.path));
    await expectLater(
      restoreFrom(clip),
      throwsA(predicate((x) => '$x'.contains('no es un respaldo'))),
    );
  });
}
