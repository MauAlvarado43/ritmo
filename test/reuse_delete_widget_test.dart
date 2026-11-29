import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import 'support/fake_watch_bridge.dart';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/app/router.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart'
    as plan;

import 'reuse_delete_flow.dart';
import 'widget_test.dart' show settle;

void main() {
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());
  testWidgets(
    'an empty workout can load a routine explicitly; a recorded one cannot be overwritten',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final workouts = WorkoutRepository(db),
          routines = RoutineRepository(db, WorkoutRepository(db));
      final empty = (await tester.runAsync(
        () => workouts.startWorkout('Borrador libre'),
      ))!;
      final routine = (await tester.runAsync(
        () => routines.save('Torso', const [
          plan.RoutineExercise(name: 'Press', group: 'Pecho', milliLb: 45000),
        ]),
      ))!;
      final other = (await tester.runAsync(
        () => routines.save('Piernas', const [
          plan.RoutineExercise(
            name: 'Sentadilla',
            group: 'Piernas',
            milliLb: 90000,
          ),
        ]),
      ))!;
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
            ],
            child: const FitnessApp(),
          ),
        );
        await settle(tester);
        await tester.tap(find.byKey(const Key('resume-workout')));
        await settle(tester);
        Future<void> choose() async {
          await tester.tap(find.byKey(const Key('apply-routine')));
          await settle(tester);
          await tester.tap(find.byKey(Key('choose-routine-$routine')));
          await settle(tester);
        }

        await choose();
        expect(find.byKey(const Key('replace-empty-workout')), findsOneWidget);
        await tester.tap(find.text('Cancelar'));
        await settle(tester);
        expect(await tester.runAsync(workouts.activeId), empty);
        await choose();
        await tester.tap(find.byKey(const Key('replace-empty-workout')));
        await settle(tester);
        final active = (await tester.runAsync(workouts.activeId))!;
        expect(active, isNot(empty));
        final w = (await tester.runAsync(() => workouts.getWorkout(active)))!;
        await tester.tap(
          find.byKey(Key('choose-exercise-${w.exercises.first.id}')),
        );
        await settle(tester);
        await tester.scrollUntilVisible(
          find.byKey(const Key('quick-save-set')),
          140,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('quick-save-set')));
        await settle(tester);
        final container = ProviderScope.containerOf(
          tester.element(find.byType(FitnessApp)),
        );
        container.read(routerProvider).go('/routines');
        await settle(tester);
        await tester.tap(find.byKey(Key('start-routine-$other')));
        await settle(tester);
        expect(find.byKey(const Key('replace-empty-workout')), findsNothing);
        expect(find.text('Continuar entrenamiento'), findsOneWidget);
        await tester.tap(find.text('Cancelar'));
        await settle(tester);
        expect(await tester.runAsync(workouts.activeId), active);
        expect(
          (await tester.runAsync(() => workouts.getWorkout(active)))!.setCount,
          1,
        );
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
    },
  );
  testWidgets(
    'new workout selects and reuses a routine; record deletion can be canceled and updates history/stats',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      try {
        await reuseDeleteFlow(tester, db, settle);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
    },
  );
}
