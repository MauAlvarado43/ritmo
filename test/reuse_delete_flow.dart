import 'support/training_ui.dart';

import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import 'support/fake_watch_bridge.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/app/router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/data/app_database.dart'
    hide RoutineExercise;
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/reminders/application/providers.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/running/data/running_repository.dart';
import 'package:fitness_local_first/features/statistics/data/statistics_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

import 'support/fake_reminders.dart';

Future<void> reuseDeleteFlow(
  WidgetTester tester,
  AppDatabase db,
  Future<void> Function(WidgetTester) settle,
) async {
  final workouts = WorkoutRepository(db),
      routines = RoutineRepository(db, WorkoutRepository(db));
  final id = (await tester.runAsync(
    () => routines.save('Torso reutilizable', const [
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
    ]),
  ))!;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
      ],
      child: const FitnessApp(),
    ),
  );
  await settle(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FitnessApp)),
  );
  final day = DateTime.now();
  container.read(selectedDayProvider.notifier).select(day);

  Future<void> tapVisible(Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      140,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> start() async {
    container.read(routerProvider).go('/training');
    await settle(tester);
    await tapVisible(find.byKey(Key('training-start-routine-$id')));
  }

  await start();
  final firstId = (await tester.runAsync(workouts.activeId))!;
  final first = (await tester.runAsync<Workout?>(
    () => workouts.getWorkout(firstId),
  ))!;
  expect(first.routineId, id);
  expect(first.focus, 'Pecho + Espalda');
  expect(first.timerStartedAtMs, isNotNull);
  expect(first.setCount, 0);
  await tapVisible(
    find.byKey(Key('choose-exercise-${first.exercises.first.id}')),
  );
  await openLoad(tester);
  expect(
    tester
        .widget<TextField>(find.byKey(const Key('quick-load')))
        .controller!
        .text,
    '45',
  );
  await tester.enterText(find.byKey(const Key('quick-load')), '55');
  await tester.tap(find.text('Aplicar carga'));
  await tester.pumpAndSettle();
  await tapVisible(find.byKey(const Key('quick-save-set')));
  await tapVisible(find.byKey(const Key('finish-workout')));
  await tester.tap(find.byKey(const Key('confirm-finish-workout')));
  await settle(tester);
  container.read(routerProvider).go('/workouts/$firstId');
  await settle(tester);
  await tapVisible(find.byKey(Key('delete-workout-$firstId')));
  expect(find.text('¿Eliminar entrenamiento?'), findsOneWidget);
  await tester.tap(find.text('Cancelar'));
  await settle(tester);
  expect(
    (await tester.runAsync(() => workouts.watchHistory().first))!.length,
    1,
  );
  expect(
    (await tester.runAsync(() => StatsRepository(db).load(7, day)))!.sets,
    1,
  );

  container.read(routerProvider).go('/training');
  container
      .read(selectedDayProvider.notifier)
      .select(day.add(const Duration(days: 1)));
  await settle(tester);
  await start();
  final secondId = (await tester.runAsync(workouts.activeId))!;
  final second = (await tester.runAsync<Workout?>(
    () => workouts.getWorkout(secondId),
  ))!;
  expect(secondId, isNot(firstId));
  expect(second.performedOn, dateKey(day.add(const Duration(days: 1))));
  expect(second.setCount, 0);
  expect(second.exercises.first.defaultMilliLb, 45000);
  await tapVisible(
    find.byKey(Key('choose-exercise-${second.exercises.first.id}')),
  );
  await openLoad(tester);
  expect(
    tester
        .widget<TextField>(find.byKey(const Key('quick-load')))
        .controller!
        .text,
    '55',
  );
  await tester.tap(find.text('Aplicar carga'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('delete-workout-$secondId')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('confirm-delete-record')));
  await settle(tester);
  expect(await tester.runAsync(workouts.activeId), isNull);
  container.read(routerProvider).go('/workouts/$firstId');
  await settle(tester);
  await tapVisible(find.byKey(Key('delete-workout-$firstId')));
  await tester.tap(find.byKey(const Key('confirm-delete-record')));
  await settle(tester);
  expect(await tester.runAsync(() => workouts.watchHistory().first), isEmpty);
  expect(
    (await tester.runAsync(() => StatsRepository(db).load(7, day)))!.sets,
    0,
  );
  expect((await tester.runAsync(() => routines.get(id)))!.exercises.length, 2);

  final runId = (await tester.runAsync(
    () => RunningRepository(db).manualRun(dateKey(day), 1800000, 5000000),
  ))!;
  await settle(tester);
  container.read(selectedDayProvider.notifier).select(day);
  container.read(routerProvider).go('/runs/$runId');
  await settle(tester);
  await tapVisible(find.byKey(Key('delete-run-$runId')));
  await tester.tap(find.byKey(const Key('confirm-delete-record')));
  await settle(tester);
  expect(
    await tester.runAsync(() => RunningRepository(db).watchRuns().first),
    isEmpty,
  );
  expect(
    (await tester.runAsync(() => StatsRepository(db).load(7, day)))!.km,
    0,
  );
  container.read(routerProvider).go('/health');
  await settle(tester);
  expect(find.textContaining('Agua'), findsNothing);
  container.read(routerProvider).go('/meals');
  await settle(tester);
  await tester.tap(find.text('Agua'));
  await settle(tester);
  await tester.scrollUntilVisible(
    find.text('Agua del día'),
    180,
    scrollable: find.byType(Scrollable).first,
  );
  expect(find.text('Agua del día'), findsOneWidget);
  expect(tester.takeException(), isNull);
}
