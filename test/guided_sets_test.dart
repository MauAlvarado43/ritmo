import 'package:drift/native.dart';
import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import 'support/fake_watch_bridge.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/app/theme.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/workouts/presentation/workout_screen.dart';

import 'widget_test.dart' show settle;

void main() {
  testWidgets(
    'meeting a set target offers next exercise without recording goals or forcing order',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = WorkoutRepository(db);
      final id = await tester.runAsync(() => repo.startWorkout('Guiado'));
      final press = await tester.runAsync(
        () => repo.addExercise(
          id!,
          'Press',
          targetSets: 1,
          targetReps: 10,
          defaultMilliLb: 45000,
        ),
      );
      final row = await tester.runAsync(
        () => repo.addExercise(
          id!,
          'Remo',
          targetSets: 2,
          targetReps: 8,
          defaultMilliLb: 60000,
        ),
      );
      Future<void> tap(Finder f) async {
        await tester.scrollUntilVisible(
          f,
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await settle(tester);
      }

      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
            ],
            child: MaterialApp(
              theme: buildAppTheme(),
              home: WorkoutScreen(id: id!),
            ),
          ),
        );
        await settle(tester);
        await tap(find.byKey(Key('choose-exercise-$press')));
        await tap(find.byKey(const Key('quick-save-set')));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 450)),
        );
        await tap(find.text('Elegir siguiente ejercicio'));
        await tap(find.byKey(Key('choose-exercise-$row')));
        expect(find.text('60 lb'), findsOneWidget);
        final saved = (await tester.runAsync(() => repo.getWorkout(id)))!;
        expect(saved.exercises.first.sets.single.repetitions, 10);
        expect(saved.exercises.last.sets, isEmpty);
        await tester.tap(find.byTooltip('Volver'));
        await settle(tester);
        await tap(find.byKey(const Key('completed-exercises')));
        await tap(find.byKey(Key('choose-exercise-$press')));
        await tap(find.text('Añadir una serie extra'));
        await tap(find.byKey(const Key('quick-save-set')));
        final extra = (await tester.runAsync(() => repo.getWorkout(id)))!;
        expect(extra.setCount, 2);
        expect(extra.exercises.last.sets, isEmpty);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await tester.runAsync(db.close);
      }
    },
  );
}
