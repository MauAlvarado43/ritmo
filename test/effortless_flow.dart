import 'support/training_ui.dart';

import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import 'support/fake_watch_bridge.dart';

import 'package:fitness_local_first/features/reminders/application/providers.dart';

import 'support/fake_reminders.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/app/router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/nutrition/data/nutrition_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/domain/workout.dart';

/// Shared real UI acceptance path, also run against Android's SQLite executor.
Future<void> effortlessFlow(
  WidgetTester tester,
  AppDatabase db,
  Future<void> Function(WidgetTester) settle,
) async {
  Future<void> visible(Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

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
  container.read(selectedDayProvider.notifier).select(DateTime(2024, 6, 10));
  container.read(routerProvider).go('/routines');
  await settle(tester);
  await tester.tap(find.byKey(const Key('create-routine')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('routine-name')), 'Torso cómodo');
  Future<void> addExercise(String name, String load) async {
    await tapTraining(tester, find.byKey(const Key('add-routine-exercise')));
    await tester.enterText(
      find.byKey(const Key('routine-exercise-name')),
      name,
    );
    await visible(find.byKey(const Key('routine-exercise-load')));
    await tester.enterText(
      find.byKey(const Key('routine-exercise-load')),
      load,
    );
    await tester.tap(find.byKey(const Key('save-routine-exercise')));
    await tester.pumpAndSettle();
  }

  await addExercise('Press', '45');
  await addExercise('Remo', '60');
  await tester.tap(find.text('Guardar rutina'));
  await settle(tester);
  expect(find.text('Torso cómodo'), findsOneWidget);
  await tester.tap(find.text('Entrenar con esta rutina'));
  await settle(tester);
  final repo = WorkoutRepository(db),
      active = await tester.runAsync(() => repo.activeId());
  var workout = (await tester.runAsync(() => repo.getWorkout(active!)))!;
  expect(workout.timerStartedAtMs, isNotNull);
  expect(workout.setCount, 0);
  // Choose the second exercise first; the first one must remain unperformed.
  await visible(
    find.byKey(Key('choose-exercise-${workout.exercises.last.id}')),
  );
  await tester.tap(
    find.byKey(Key('choose-exercise-${workout.exercises.last.id}')),
  );
  await settle(tester);
  await openLoad(tester);
  expect(
    tester
        .widget<TextField>(find.byKey(const Key('quick-load')))
        .controller!
        .text,
    '60',
  );
  await tester.tap(find.text('Aplicar carga'));
  await tester.pumpAndSettle();
  await visible(find.byTooltip('Contar una repetición'));
  await tester.tap(find.byTooltip('Contar una repetición'));
  await tester.pumpAndSettle();
  await visible(find.byKey(const Key('quick-save-set')));
  await tester.tap(find.byKey(const Key('quick-save-set')));
  await settle(tester);
  workout = (await tester.runAsync<Workout?>(() => repo.getWorkout(active!)))!;
  expect(workout.exercises.first.sets, isEmpty);
  expect(workout.exercises.last.sets.single.repetitions, 13);
  expect(workout.exercises.last.sets.single.loadMilliLb, 60000);
  await visible(find.byKey(const Key('finish-workout')));
  await tester.tap(find.byKey(const Key('finish-workout')));
  await settle(tester);
  await tester.tap(find.byKey(const Key('confirm-finish-workout')));
  await settle(tester);
  expect(
    (await tester.runAsync(() => repo.watchHistory().first))!
        .single
        .performedOn,
    '2024-06-10',
  );

  container.read(routerProvider).go('/meals');
  await settle(tester);
  await tester.tap(find.text('Agua'));
  await settle(tester);
  await tester.tap(find.byKey(const Key('water-250')));
  await settle(tester);
  expect(
    (await tester.runAsync(() => db.select(db.waterEntries).get()))!
        .single
        .performedOn,
    '2024-06-10',
  );
  await tester.tap(find.text('Menús'));
  await settle(tester);
  await tester.tap(find.text('Banco de alimentos'));
  await settle(tester);
  await tester.tap(find.byKey(const Key('create-food')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('food-name')), 'Huevo');
  await tester.enterText(find.byKey(const Key('food-serving')), '1 pieza');
  await tester.enterText(find.byKey(const Key('food-kcal')), '70');
  await tester.tap(find.text('Guardar alimento'));
  await settle(tester);
  await tester.tap(find.text('Volver a menús'));
  await settle(tester);
  await tester.tap(find.byKey(const Key('add-menu')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('meal-name')),
    'Huevos del desayuno',
  );
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await visible(find.text('Añadir del banco de alimentos'));
  await tester.tap(find.text('Añadir del banco de alimentos'));
  await settle(tester);
  await tester.tap(find.text('Huevo'));
  await settle(tester);
  await visible(find.byTooltip('Media porción más'));
  await tester.tap(find.byTooltip('Media porción más'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Guardar menú'));
  await settle(tester);
  final nutrition = NutritionRepository(db);
  expect(
    (await tester.runAsync(() => nutrition.watchMenus().first))!.single.kcal,
    105,
  );
  await tester.tap(find.text('Registrar'));
  await tester.pumpAndSettle();
  await visible(find.byKey(const Key('meal-time')));
  await tester.tap(find.byKey(const Key('meal-time')));
  await tester.pumpAndSettle();
  final timeInputs = find.descendant(
    of: find.byType(TimePickerDialog),
    matching: find.byType(TextFormField),
  );
  await tester.enterText(timeInputs.at(0), '7');
  await tester.enterText(timeInputs.at(1), '15');
  await tester.tap(
    find.text(
      MaterialLocalizations.of(tester.element(find.byType(TimePickerDialog)))
          .okButtonLabel,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Guardar comida'));
  await settle(tester);
  final meal = (await tester.runAsync(() => nutrition.watchMeals().first))!
      .single;
  expect(meal.kcal, 105);
  expect(meal.performedOn, '2024-06-10');
  expect(meal.minuteOfDay! % 60, 15);
  expect((meal.minuteOfDay! ~/ 60) % 12, 7);
  await tester.tap(find.text('Registrar'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Guardar comida'));
  await settle(tester);
  expect(
    (await tester.runAsync(() => nutrition.watchMeals().first))!.length,
    2,
  );
  expect(tester.takeException(), isNull);
}
