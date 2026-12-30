import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/features/session/session.dart';
import 'package:fitness_local_first/features/session/session_screen.dart';
import 'package:fitness_local_first/ui/theme/skin.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// The plan decides when an exercise ends: not one set before.
void main() {
  prepare();
  // With the letters of the app: those of the tests are wider and do not fit in a narrow phone.
  setUpAll(() async {
    for (final (family, file) in [
      ('Barlow', 'Barlow-600'),
      ('BarlowCond', 'BarlowSemiCondensed-600'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });
  setUp(() async => store = await openStore(signedIn: false));

  Map<String, dynamic> item(String id, int sets) => {
    'exercise_id': id,
    'name': 'Ejercicio $id',
    'muscles': ['chest'],
    'sets': sets,
    'reps': 10,
    'weight_lb': 80,
    'rest': 90,
  };

  Future<void> begin(List<Map<String, dynamic>> items, {int index = 0}) => store.set('active', {
    'id': 'w',
    'name': 'Torso',
    'started': DateTime.now().toIso8601String(),
    'paused': 0,
    'paused_at': null,
    'rest_until': null,
    'index': index,
    'items': items,
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1)));
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  testWidgets('does every planned set before going to the next exercise', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => begin([item('a', 4), item('b', 1)]));
    await tester.pumpWidget(
      MaterialApp(
        theme: Skin.of(const Color(0xFF0C6E6E), dark: false).theme,
        home: const SessionScreen(),
      ),
    );
    for (var i = 1; i <= 4; i++) {
      expect(find.text('Ejercicio a'), findsOneWidget, reason: 'serie $i');
      await tester.tap(find.text('Guardar serie'));
      await settle(tester);
    }
    expect(find.text('Ejercicio b'), findsOneWidget);
    expect(store.setsOf('w').map((s) => s['exercise_id']), ['a', 'a', 'a', 'a']);
    await tester.pumpWidget(const SizedBox());
  });

  // What was done is counted the same with and without earlier sessions to compare with.
  for (final before in [false, true]) {
    test('goes on with the last planned set, ${before ? 'with' : 'without'} history', () async {
      if (before) {
        await store.put('workouts', 'old', {'name': 'Torso', 'started_at': '2026-12-10T18:00:00Z'});
        await store.put('sets', 'old0', {
          'workout_id': 'old',
          'exercise_id': 'a',
          'exercise_name': 'Ejercicio a',
          'weight_lb': 70,
          'reps': 10,
          'position': 0,
          'done_at': '2026-12-10T18:00:00Z',
        });
      }
      await begin([item('a', 4), item('b', 1)]);
      final seen = <int>[];
      for (var i = 0; i < 4; i++) {
        await Session.current!.record(Session.current!.exercises[0].proposal);
        seen.add(Session.current!.index);
      }
      expect(seen, [0, 0, 0, 1]);
      await Session.current!.record(Session.current!.exercises[1].proposal);
      expect(Session.current!.restUntil, isNull);
    });
  }

  Future<void> record() {
    final now = Session.current!;
    return now.record(now.exercises[now.index].proposal);
  }

  test('the same exercise twice in a routine is done twice', () async {
    await begin([item('a', 2), item('b', 1), item('a', 2)]);
    for (var i = 0; i < 3; i++) {
      await record();
    }
    List<int> done() => [for (final e in Session.current!.exercises) e.done.length];
    expect(Session.current!.index, 2);
    expect(done(), [2, 1, 0]);
    await record();
    await record();
    expect(done(), [2, 1, 2]);
  });

  test('after the last set comes one that has sets left, also one skipped', () async {
    await begin([item('a', 1), item('b', 1), item('c', 1)], index: 1);
    await record();
    expect(Session.current!.index, 2);
    await record();
    expect(Session.current!.index, 0);
    expect(Session.current!.restUntil, isNotNull);
    await record();
    expect(Session.current!.restUntil, isNull);
  });

  test('an exercise that is changed for another is done as the new one', () async {
    await begin([
      {...item('plank', 3), 'reps': null, 'seconds': 45},
    ]);
    await Session.current!.replaceExercise({'id': 'press', 'name': 'Press', 'tracking': 'weight'});
    var now = Session.current!.exercises.single;
    expect((now.timed, now.sets, now.proposal.reps), (false, 3, 10));
    await Session.current!.replaceExercise({'id': 'plank', 'name': 'Plancha', 'tracking': 'time'});
    now = Session.current!.exercises.single;
    expect((now.timed, now.proposal.seconds), (true, 40));
  });
}
