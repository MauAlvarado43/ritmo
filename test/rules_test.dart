import 'dart:convert';
import 'dart:io';

import 'package:fitness_local_first/core/format.dart';
import 'package:fitness_local_first/data/live.dart';
import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/domain/doc.dart';
import 'package:fitness_local_first/domain/muscles.dart';
import 'package:fitness_local_first/features/exercises/catalog_groups.dart';
import 'package:fitness_local_first/features/food/diet_draft.dart';
import 'package:fitness_local_first/features/food/food_day.dart';
import 'package:fitness_local_first/features/session/session_exercise.dart';
import 'package:fitness_local_first/features/workouts/workout_detail.dart';
import 'package:fitness_local_first/features/workouts/workout_draft.dart';
import 'package:fitness_local_first/ui/charts/chart_layout.dart';
import 'package:fitness_local_first/ui/charts/chart_point.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// The rules behind the screens, without drawing them.
void main() {
  test('one can reach every exercise of the catalog by its muscle and by its equipment', () {
    final catalog = (jsonDecode(File('assets/data/catalog.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    for (final e in catalog) {
      expect(groups.where((g) => worksGroup(e, g)), isNotEmpty, reason: '${e['slug']}');
      expect(gears, contains(gearOf(e)));
    }
  });

  prepare();
  setUp(() async => store = await openStore());

  Future<void> lifted(String workout, String day, List<(num, int)> sets) async {
    await store.put('workouts', workout, {
      'name': 'Torso',
      'started_at': '${day}T18:00:00Z',
      'ended_at': '${day}T19:00:00Z',
      'seconds': 3600,
    });
    for (final (i, (lb, reps)) in sets.indexed) {
      await store.put('sets', '$workout$i', {
        'workout_id': workout,
        'exercise_id': 'x',
        'exercise_name': 'Press',
        'muscles': ['chest'],
        'weight_lb': lb,
        'reps': reps,
        'position': i,
        'done_at': '${day}T18:0$i:00Z',
      });
    }
  }

  const press = {'exercise_id': 'x', 'name': 'Press', 'sets': 3, 'reps': 10, 'weight_lb': 80};

  test('a set proposes last time, then the previous one', () async {
    expect(SessionExercise('now', press).proposal.lb, 80);
    await lifted('before', '2026-12-10', [(90, 10), (95, 8)]);
    expect(SessionExercise('now', press).proposal.lb, 90);
    await lifted('now', '2026-12-20', [(100, 6)]);
    final exercise = SessionExercise('now', press);
    expect((exercise.proposal.lb, exercise.proposal.reps), (100, 6));
    expect(exercise.finished, isFalse);
  });

  test('a record beats every set before it, also those of today', () async {
    expect(SessionExercise('now', press).isRecord(const SetValues(lb: 200, reps: 5)), isFalse);
    await lifted('before', '2026-12-10', [(100, 5)]);
    await lifted('now', '2026-12-20', [(110, 5)]);
    final exercise = SessionExercise('now', press);
    expect(exercise.isRecord(const SetValues(lb: 105, reps: 5)), isFalse);
    expect(exercise.isRecord(const SetValues(lb: 115, reps: 5)), isTrue);
    WorkoutDetail detail(String id) => WorkoutDetail(store.get('workouts', id)!, store.setsOf(id));
    expect(detail('now').records, ['Press: 110 lb × 5']);
    expect(detail('before').records, isEmpty);
  });

  test('correcting a session keeps its sets and removes the ones taken out', () async {
    await lifted('w', '2026-12-10', [(90, 10), (95, 8)]);
    final draft = WorkoutDraft(store.get('workouts', 'w'))..minutes = 30;
    draft.exercises.single.sets.removeAt(0);
    draft.exercises.single.addSet();
    expect(draft.problem, isNull);
    await draft.save();
    final sets = store.setsOf('w');
    expect([for (final s in sets) s['weight_lb']], [95, 95]);
    expect(sets.first['id'], 'w1');
    expect(store.get('workouts', 'w')!['seconds'], 1800);
    draft.when = DateTime.now().add(const Duration(days: 1));
    expect(draft.problem, isNotNull);
  });

  test('checking a meal of the diet logs it, and checking it again takes it back', () async {
    const plan = {
      'name': 'Desayuno',
      'time': '08:00',
      'items': [
        {'name': 'Huevo', 'kcal': 70, 'protein': 6, 'carbs': 0, 'fat': 5, 'quantity': 2},
      ],
    };
    await store.put('diets', 'd', {
      'member_id': store.myId,
      'updated_at': '2026-12-01T00:00:00Z',
      'meals': [plan],
    });
    await store.put('meals', 'snack', {
      'day': iso(today),
      'time': '11:00',
      'name': 'Colación',
      'items': <Doc>[],
      'kcal': 100,
      'protein': 0,
      'carbs': 0,
      'fat': 0,
    });
    var food = FoodDay(today);
    await food.toggle(food.planned.single);
    food = FoodDay(today);
    expect(food.eaten.kcal, 240);
    expect(food.extra.single['id'], 'snack');
    await food.toggle(food.planned.single);
    expect(FoodDay(today).eaten.kcal, 100);
  });

  test('a diet without targets uses the sum of its meals', () {
    final draft = DietDraft();
    (draft.meals.first['items'] as List).add({
      'name': 'Avena',
      'kcal': 150,
      'protein': 5,
      'carbs': 27,
      'fat': 3,
      'quantity': 2,
    });
    final diet = draft.build(name: ' Mía ', notes: '', targets: {'kcal': '', 'protein': '120'});
    expect((diet['name'], diet['kcal'], diet['protein']), ('Mía', 300, 120));
  });

  test('a chart has round steps and finds the value under the finger', () {
    final data = [for (var i = 0; i < 5; i++) ChartPoint('$i', 100.0 + i * 37)];
    final at = ChartLayout(data, line: false, width: 346);
    expect((at.low, at.high, at.step), (0, 300, 100));
    for (var i = 0; i < 5; i++) {
      expect(at.nearest(at.x(i)), i);
    }
  });

  testWidgets('what reads the store is drawn again when it changes, even if it is const', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(textDirection: TextDirection.ltr, child: _Count()),
    );
    expect(find.text('0'), findsOneWidget);
    await tester.runAsync(() => store.put('water', 'w', {'day': iso(today), 'ml': 250}));
    await tester.pump();
    expect(find.text('250'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => store.remove('water', 'w'));
    expect(tester.takeException(), isNull);
  });
}

class _Count extends LiveWidget {
  const _Count();
  @override
  Widget build(BuildContext context) => Text('${store.waterOn(today)}');
}
