import 'dart:convert';
import 'dart:io';

import '../core/format.dart';
import '../data/store/store.dart';
import '../devices/devices.dart';
import '../domain/doc.dart';
import '../domain/nutrition.dart';
import 'old_names.dart';
import 'old_pulse.dart';
import 'old_tables.dart';

/// Brings everything from the database of Ritmo 0.8 and earlier, and says how much of each thing.
/// Every row keeps its id, so running it again would not repeat anything.
Future<Map<String, int>> importOldDatabase(File original, Store store) async {
  final old = await OldTables.open(original);
  try {
    final work = _Import(old, store);
    await work.routines();
    await work.training();
    await work.food();
    await work.body();
    await work.health();
    await work.preferences();
    return work.count;
  } finally {
    await old.close();
    store.touch();
  }
}

class _Import {
  _Import(this.old, this.store);
  final OldTables old;
  final Store store;
  final Map<String, int> count = {};

  Future<void> _keep(String kind, String id, Doc doc, String name) async {
    await store.put(kind, id, doc, quiet: true);
    count[name] = (count[name] ?? 0) + 1;
  }

  // ---- exercises: the ones in the catalog by their name; the others, as one's own

  late final _catalog = CatalogNames(store.catalog);
  late final _made = {for (final e in store.list('exercises')) CatalogNames.keyOf(e['name']): e};

  Future<Doc> _exercise(Object? raw, Object? group) async {
    final name = '$raw'.trim(), key = CatalogNames.keyOf(name);
    final muscles = oldMuscles[group] ?? ['abs'];
    final known = _catalog.find(name, muscles) ?? _made[key];
    if (known != null) return known;
    final id = newId();
    final doc = {
      'name': name,
      'description': '',
      'steps': [],
      'muscles': muscles,
      'secondary': [],
      'equipment': '',
      'level': 0,
      'tracking': 'weight',
      'scope': 'personal',
      'owner_id': store.myId,
    };
    await _keep('exercises', id, doc, 'ejercicios propios');
    return _made[key] = {...doc, 'id': id};
  }

  Future<void> routines() async {
    final items = await old.all('routine_exercises', by: 'position');
    for (final r in await old.all('workout_routines', by: 'created_at_ms')) {
      await _keep('routines', '${r['id']}', {
        'name': r['name'],
        'notes': '',
        'days': [],
        'items': [
          for (final i in items)
            if (i['routine_id'] == r['id']) await _item(i),
        ],
        'scope': 'personal',
        'member_id': store.myId,
        'owner_id': store.myId,
        'updated_at': stamp(moment(r['updated_at_ms'])),
      }, 'rutinas');
    }
  }

  Future<Doc> _item(Row i) async {
    final exercise = await _exercise(i['name'], i['muscle_group']);
    return {
      'exercise_id': exercise['id'],
      'name': exercise['name'],
      'muscles': exercise['muscles'],
      'sets': whole(i['target_sets'])!.clamp(1, 20),
      'reps': whole(i['target_reps']),
      'reps_max': null,
      'weight_lb': pounds(i['default_milli_lb']),
      'seconds': null,
      'rest': 90,
      'note': '',
    };
  }

  // ---- sessions and runs

  late final Set<String> _fromWatch;
  late final OldPulse _pulse;

  Future<void> training() async {
    _fromWatch = {for (final r in await old.all('wear_receipts')) '${r['id']}'};
    _pulse = await OldPulse.read(old);
    final exercises = await old.all('session_exercises', by: 'position');
    final sets = <Object?, List<Row>>{};
    for (final s in await old.all('workout_sets', by: 'position')) {
      (sets[s['exercise_id']] ??= []).add(s);
    }
    for (final w in await old.all(
      'workout_sessions',
      where: 'deleted_at_ms is null',
      by: 'started_at_ms',
    )) {
      final done = [
        for (final e in exercises)
          if (e['session_id'] == w['id']) (e, sets[e['id']] ?? const <Row>[]),
      ];
      // One without sets says nothing.
      if (done.any((e) => e.$2.isNotEmpty)) await _workout(w, done);
    }
    await _runs();
  }

  Future<void> _workout(Row w, List<(Row, List<Row>)> done) async {
    final written = moment(w['started_at_ms']), start = onDay(written, w['performed_on']);
    final shift = start.difference(written);
    final end = moment(w['completed_at_ms'] ?? w['updated_at_ms']).add(shift);
    final elapsed = (whole(w['elapsed_ms']) ?? 0) ~/ 1000;
    await _keep('workouts', '${w['id']}', {
      'routine_id': w['routine_id'],
      'name': w['title'],
      'started_at': stamp(start),
      'ended_at': stamp(end),
      'seconds': elapsed > 0 ? elapsed : end.difference(start).inSeconds,
      'source': _fromWatch.contains(w['id']) ? 'watch' : 'phone',
      'notes': '',
      ..._pulse.during(w['id'], written),
    }, 'entrenamientos');
    var position = 0;
    for (final (row, sets) in done) {
      final exercise = await _exercise(row['name'], row['muscle_group']);
      for (final s in sets) {
        await _keep('sets', '${s['id']}', {
          'workout_id': w['id'],
          'exercise_id': exercise['id'],
          'exercise_name': exercise['name'],
          'muscles': exercise['muscles'],
          'position': position++,
          'reps': whole(s['repetitions']),
          'weight_lb': pounds(s['weight_milli_lb'], s['weight_grams']),
          'seconds': null,
          'done_at': stamp(moment(s['recorded_at_ms']).add(shift)),
        }, 'series');
      }
    }
  }

  Future<void> _runs() async {
    final points = await old.all('run_points', by: 'measured_at_ms');
    for (final r in await old.all(
      'run_sessions',
      where: "deleted_at_ms is null and status = 'completed'",
    )) {
      final written = moment(r['created_at_ms']), seconds = whole(r['elapsed_ms'])! ~/ 1000;
      final way = [
        for (final q in points)
          if (q['run_id'] == r['id']) (q, whole(q['measured_at_ms'])!),
      ];
      await _keep('runs', '${r['id']}', {
        'started_at': stamp(onDay(written, r['performed_on'])),
        'seconds': seconds < 1 ? 1 : seconds,
        'meters': thousandths(r['distance_mm']),
        'avg_hr': _pulse.during(r['id'], written)['avg_hr'],
        'source': r['source'] == 'manual'
            ? 'manual'
            : _fromWatch.contains(r['id'])
            ? 'watch'
            : 'phone',
        'route': [
          for (final (q, at) in way) [q['latitude'], q['longitude'], (at - way.first.$2) ~/ 1000],
        ],
      }, 'carreras');
    }
  }

  // ---- food

  Future<void> food() async {
    // One that the app already brings is not repeated.
    final names = {for (final f in store.list('foods')) plain(f['name'])};
    for (final f in await old.all('foods')) {
      if (!names.add(plain('${f['name']}'))) continue;
      await _keep('foods', '${f['id']}', {
        'name': f['name'],
        'portion': f['serving'],
        'kcal': f['kcal'],
        'protein': thousandths(f['protein_milli_g']),
        'carbs': thousandths(f['carbs_milli_g']),
        'fat': thousandths(f['fat_milli_g']),
        'mine': true,
      }, 'alimentos');
    }
    for (final m in await old.all('meal_menus')) {
      if (!names.add(plain('${m['name']}'))) continue;
      await _keep('foods', '${m['id']}', {
        'name': m['name'],
        'portion': '1 menú',
        ...sumFoods(_parts(m['components_json'])).asDoc,
        'kcal': m['kcal'],
        'mine': true,
      }, 'menús');
    }
    for (final m in await old.all('meal_entries', where: "status = 'eaten'")) {
      await _keep('meals', '${m['id']}', _meal(m), 'comidas');
    }
    for (final w in await old.all('water_entries')) {
      final doc = {'day': w['performed_on'], 'ml': whole(w['amount_ml'])};
      await _keep('water', '${w['id']}', doc, 'registros de agua');
    }
  }

  List<Doc> _parts(Object? json) => [
    for (final c in jsonDecode('${json ?? '[]'}') as List)
      {
        'name': c['name'],
        'portion': c['serving'],
        'quantity': thousandths(c['quantityMilli'] ?? 1000),
        'kcal': c['kcalPerServing'],
        'protein': thousandths(c['proteinMilliG']),
        'carbs': thousandths(c['carbsMilliG']),
        'fat': thousandths(c['fatMilliG']),
      },
  ];

  /// When the hour was not written.
  static const _hours = {'Desayuno': '08:30', 'Comida': '14:30', 'Cena': '20:30', 'Snack': '17:30'};

  Doc _meal(Row m) {
    final minute = whole(m['minute_of_day']), parts = _parts(m['components_json']);
    String two(int n) => n.toString().padLeft(2, '0');
    final kcal = whole(m['kcal'])!.toDouble();
    return {
      'day': m['performed_on'],
      'time': minute == null
          ? _hours[m['meal_type']] ?? '12:00'
          : '${two(minute ~/ 60)}:${two(minute % 60)}',
      'name': m['meal_type'] == 'Snack' ? 'Colación' : m['meal_type'],
      'items': parts.isNotEmpty
          ? parts
          : [
              {
                'name': m['name'],
                'portion': '1 porción',
                'quantity': 1,
                'kcal': kcal,
                'protein': 0,
                'carbs': 0,
                'fat': 0,
              },
            ],
      ...sumFoods(parts).asDoc,
      'kcal': kcal,
    };
  }

  // ---- body and sleep

  Future<void> body() async {
    for (final m in await old.all('body_measurements')) {
      await _keep('measurements', '${m['id']}', {
        'day': m['performed_on'],
        if (m['weight_grams'] != null) 'weight_kg': kilos(m['weight_grams']),
        if (m['waist_mm'] != null) 'waist': whole(m['waist_mm'])! / 10,
        'source': 'manual',
      }, 'medidas');
    }
    for (final s in await old.all('sleep_entries')) {
      await _keep('sleep', '${s['id']}', {
        'started_at': stamp(moment(s['start_at_ms'])),
        'ended_at': stamp(moment(s['end_at_ms'])),
        'stages': [],
        'source': 'manual',
      }, 'noches');
    }
  }

  /// What came from Samsung keeps the id that reading it again gives, so it will not show up twice.
  Future<void> health() async {
    for (final r in await old.all(
      'health_records',
      where: "kind in ('sleep', 'steps', 'weight')",
    )) {
      final data = (jsonDecode('${r['payload_json']}') as Map)['data'] as Map? ?? const {};
      final day = iso(moment(r['start_at_ms']));
      switch (r['kind']) {
        case 'sleep':
          await _keep('sleep', Devices.idOf('sleep', '${r['external_id']}'), {
            'started_at': stamp(moment(r['start_at_ms'])),
            'ended_at': stamp(moment(r['end_at_ms'])),
            'source': 'health',
            'stages': [for (final s in data['stages'] as List? ?? []) ?_stage(s)],
          }, 'noches');
        case 'steps' when data['count'] != null:
          final on = '${data['day'] ?? day}', doc = {'day': on, 'steps': whole(data['count'])};
          await _keep('steps', Devices.idOf('steps', on), doc, 'días de pasos');
        case 'weight' when data['grams'] != null && !_weighed(day):
          await _keep('measurements', Devices.idOf('measurements', 'weight:$day'), {
            'day': day,
            'weight_kg': kilos(data['grams']),
            'source': 'health',
          }, 'medidas');
      }
    }
  }

  bool _weighed(String day) =>
      store.list('measurements').any((m) => m['day'] == day && m['weight_kg'] != null);

  /// Samsung's numbers for each stage. One of less than a minute is left out.
  static List? _stage(Map s) {
    const names = {1: 'awake', 2: 'light', 3: 'awake', 4: 'light', 5: 'deep', 6: 'rem', 7: 'awake'};
    final name = names[s['stage']],
        minutes = ((s['endMs'] as num) - (s['startMs'] as num)) ~/ 60000;
    return name == null || minutes < 1 ? null : [name, minutes];
  }

  // ---- who one is, targets and reminders

  Future<void> preferences() async {
    final me = (await old.all('personal_preferences')).firstOrNull;
    if (me != null) {
      await store.saveProfile({
        if ('${me['name']}'.trim().isNotEmpty) 'name': me['name'],
        'goal': me['goal'],
        if (me['height_mm'] != null) 'height_cm': whole(me['height_mm'])! / 10,
      });
      await store.saveGoals({
        'weekly_workouts': ?me['weekly_workouts'],
        'kcal': ?me['daily_kcal'],
        'sleep_min': ?me['sleep_target_minutes'],
      });
    }
    final reminders = await old.all('local_reminders');
    if (reminders.isEmpty) return;
    await store.set('reminders', {
      for (final r in reminders)
        '${r['id']}': {'on': r['enabled'] == 1, 'minute': r['minute_of_day']},
    });
  }
}
