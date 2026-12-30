import 'dart:convert';
import 'dart:io';

import 'package:fitness_local_first/core/format.dart';
import 'package:fitness_local_first/features/exercises/catalog_groups.dart';
import 'package:fitness_local_first/local/merged_exercises.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  prepare();
  final merged = jsonDecode(File('assets/data/merged.json').readAsStringSync()) as Map;

  test('no exercise is twice, their names are short and each one is in a group', () async {
    final s = await openStore(signedIn: false),
        names = [for (final e in s.catalog) plain(e['name'])];
    expect(names.toSet(), hasLength(names.length));
    expect(names.where((n) => n.length > 36), isEmpty);
    for (final e in s.catalog) {
      expect(gears, contains(gearOf(e)));
      expect((e['muscles'] as List), isNotEmpty);
    }
    for (final MapEntry(:key, :value) in merged.entries) {
      expect(s.exercise(key), isNull);
      expect(s.exercise(value), isNotNull);
    }
  });

  test('what was logged with a repeated exercise goes to the one that stays', () async {
    final s = await openStore(signedIn: false);
    final MapEntry(key: gone, value: kept) = merged.entries.first;
    final item = {'exercise_id': gone, 'name': 'De antes', 'sets': 3};
    await s.put('exercises', 'mine', {'name': 'Mío', 'scope': 'personal', 'owner_id': s.myId});
    await s.put('routines', 'r', {
      'name': 'Empuje',
      'items': [
        item,
        {'exercise_id': 'mine', 'name': 'Mío'},
      ],
    });
    await s.put('sets', 'a', {'exercise_id': gone, 'exercise_name': 'De antes', 'reps': 8});
    await s.put('sets', 'b', {'exercise_id': kept, 'exercise_name': 'Largo', 'reps': 9});
    await s.put('sets', 'c', {'exercise_id': 'mine', 'exercise_name': 'Mío', 'reps': 10});
    await s.set('active', {
      'id': 'w',
      'items': [item],
    });
    await mergeExercises(s);
    final name = s.exercise(kept)!['name'];
    Object of(String id) => [
      s.get('sets', id)!['exercise_id'],
      s.get('sets', id)!['exercise_name'],
    ];
    expect(
      [of('a'), of('b'), of('c')],
      [
        [kept, name],
        [kept, name],
        ['mine', 'Mío'],
      ],
    );
    expect(s.get('sets', 'a')!['reps'], 8);
    expect(s.get('routines', 'r')!['items'], [
      {'exercise_id': kept, 'name': name, 'sets': 3},
      {'exercise_id': 'mine', 'name': 'Mío'},
    ]);
    expect(s.value<Map>('active')!['items'], [
      {'exercise_id': kept, 'name': name, 'sets': 3},
    ]);
  });

  test(
    "one's own that the catalog already has go to it, unless they have something else",
    () async {
      final s = await openStore(signedIn: false);
      Future<void> own(String id, String name, [Map<String, dynamic> more = const {}]) =>
          s.put('exercises', id, {
            'name': name,
            'muscles': ['triceps'],
            'scope': 'personal',
            'owner_id': s.myId,
            ...more,
          });
      await own('cup', 'Copa ');
      await own('rope', 'Extensión  soga');
      await own('kick', 'Patada');
      await own('leg-kick', 'patada', {
        'muscles': ['gluteal'],
      });
      await own('filmed', 'Copa', {'file': '/clips/copa.mp4'});
      await own('other', 'Tríceps raro');
      for (final id in ['cup', 'rope', 'kick', 'leg-kick', 'filmed', 'other']) {
        await s.put('sets', id, {'exercise_id': id, 'exercise_name': id, 'reps': 8});
      }
      await mergeExercises(s);
      await mergeExercises(s);
      expect(
        [
          for (final id in ['cup', 'rope', 'kick', 'leg-kick', 'filmed', 'other'])
            s.exercise(s.get('sets', id)!['exercise_id'])!['name'],
        ],
        [
          'Copa',
          'Jalón de tríceps con cuerda',
          'Patada de tríceps',
          'Patada de glúteo',
          'Copa',
          'Tríceps raro',
        ],
      );
      expect(s.get('sets', 'filmed')!['exercise_id'], 'filmed');
      expect(
        {
          for (final e in s.exercises)
            if (e['scope'] == 'personal') e['id'],
        },
        {'filmed', 'other'},
      );
    },
  );
}
