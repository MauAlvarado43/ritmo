import 'package:fitness_local_first/core/format.dart';
import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/devices/devices.dart';
import 'package:fitness_local_first/domain/doc.dart';
import 'package:fitness_local_first/features/food/diet_draft.dart';
import 'package:fitness_local_first/features/food/food_day.dart';
import 'package:fitness_local_first/features/running/run_screen.dart';
import 'package:fitness_local_first/features/running/running.dart';
import 'package:fitness_local_first/ui/theme/skin.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Food, measures, runs and one's own exercises.
void main() {
  prepare();
  setUp(() async => store = await openStore(signedIn: false));

  Doc food(int kcal) => {
    'name': 'Avena',
    'portion': '1 taza',
    'quantity': 1,
    'kcal': kcal,
    'protein': 5,
    'carbs': 20,
    'fat': 3,
  };

  group('two meals of the diet with the same name', () {
    setUp(
      () => store.put('diets', 'd', {
        'member_id': store.myId,
        'meals': [
          for (final time in ['11:00', '17:30', '17:30'])
            {
              'name': 'Colación',
              'time': time,
              'items': [food(100)],
            },
        ],
      }),
    );
    List<bool> eaten() {
      final day = FoodDay(today);
      return [for (final plan in day.planned) day.logged(plan) != null];
    }

    Future<void> toggle(int i) {
      final day = FoodDay(today);
      return day.toggle(day.planned[i]);
    }

    test('are checked one by one', () async {
      await toggle(0);
      expect(eaten(), [true, false, false]);
      await toggle(1);
      expect(eaten(), [true, true, false]);
      await toggle(0);
      expect(eaten(), [false, true, false]);
      expect(FoodDay(today).extra, isEmpty);
    });

    test('are told apart although the hour is corrected', () async {
      await toggle(1);
      final meal = store.list('meals').single;
      await store.put('meals', meal['id'], {...meal, 'time': '18:10'});
      expect(eaten(), [false, true, false]);
    });
  });

  test('a target that was the sum of the meals goes on being so', () {
    const keys = ['kcal', 'protein', 'carbs', 'fat'];
    Doc build(DietDraft draft, Map<String, String> written) =>
        draft.build(name: 'D', notes: '', targets: {for (final k in keys) k: written[k] ?? ''});
    void eat(DietDraft draft, int kcal) => (draft.meals.first['items'] as List).add(food(kcal));

    final first = DietDraft();
    eat(first, 1000);
    final again = DietDraft(build(first, {'protein': '150'}));
    final targets = {for (final k in keys) k: again.targetOf(k)};
    expect(targets, {'kcal': '', 'protein': '150', 'carbs': '', 'fat': ''});
    eat(again, 800);
    final saved = build(again, targets);
    expect((saved['kcal'], saved['protein']), (1800, 150));
  });

  test('what was removed or corrected by hand does not come back from Health Connect', () async {
    final yesterday = iso(addDays(today, -1));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('magnesia/health'),
      (call) async => call.method != 'read'
          ? null
          : {
              'weight': [
                {'day': yesterday, 'kg': 81.0},
                {'day': iso(today), 'kg': 80.0},
              ],
            },
    );
    final phone = Devices();
    await phone.readHealth();
    Doc of(String day) => store.list('measurements').firstWhere((m) => m['day'] == day);
    await phone.forget('measurements', of(iso(today))['id']);
    final moved = of(yesterday), before = iso(addDays(today, -2));
    await store.put('measurements', moved['id'], {...moved, 'day': before, 'source': 'manual'});
    await phone.readHealth();
    expect([for (final m in store.list('measurements')) m['day']], [before]);
  });

  test('an exercise that changes its name does so everywhere', () async {
    await store.saveExercise({
      'id': 'm',
      'name': 'Viejo',
      'muscles': ['chest'],
    });
    final item = {'exercise_id': 'm', 'name': 'Viejo', 'sets': 3};
    await store.saveRoutine({
      'id': 'r',
      'name': 'R',
      'days': <int>[],
      'items': [item],
    });
    await store.put('sets', 's', {'workout_id': 'w', 'exercise_id': 'm', 'exercise_name': 'Viejo'});
    await store.set('active', {
      'items': [
        item,
        {...item, 'exercise_id': 'x', 'name': 'Otro'},
      ],
    });
    await store.saveExercise({
      'id': 'm',
      'name': 'Nuevo',
      'muscles': ['chest'],
    });
    expect(store.get('routines', 'r')!['items'][0]['name'], 'Nuevo');
    expect(store.get('sets', 's')!['exercise_name'], 'Nuevo');
    final active = store.value<Map>('active')!['items'] as List;
    expect([for (final i in active) i['name']], ['Nuevo', 'Otro']);
  });

  testWidgets('the distance is always written with its hundredths', (tester) async {
    addTearDown(() => Running.it.meters = 0);
    for (final (meters, text) in [
      (3.0, '0.00'),
      (1002.0, '1.00'),
      (1500.0, '1.50'),
      (10250.0, '10.25'),
    ]) {
      Running.it.meters = meters;
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(meters),
          theme: Skin.of(const Color(0xFF0C6E6E), dark: false).theme,
          home: const RunScreen(),
        ),
      );
      expect(find.text(text), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
