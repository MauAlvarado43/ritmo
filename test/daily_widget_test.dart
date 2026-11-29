import 'package:fitness_local_first/ui/chart.dart';

import 'support/training_ui.dart';

import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import 'support/fake_watch_bridge.dart';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/nutrition/data/nutrition_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 5),
  );
}

void main() {
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());
  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
  }

  testWidgets(
    'meal form persists, charts update after edit, and calendar starts a past workout',
    (tester) async {
      await launch(tester);
      await tester.tap(find.text('Comida'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('add-meal')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('meal-name')),
        'Pollo con arroz',
      );
      await tester.enterText(find.byKey(const Key('meal-kcal')), '700');
      await tester.tap(find.text('Guardar comida'));
      await settle(tester);
      expect(find.text('700 kcal'), findsWidgets);
      final meal = await tester.runAsync(
        () async => (await NutritionRepository(db).watchMeals().first).single,
      );
      expect(meal!.name, 'Pollo con arroz');
      await tester.tap(find.text('Progreso'));
      await settle(tester);
      await tapTraining(tester, find.byKey(const Key('stats-food')));
      await settle(tester);
      expect(
        tester
            .widget<RecordChart>(find.byType(RecordChart).first)
            .values
            .single
            .value,
        700,
      );
      await tester.runAsync(
        () => NutritionRepository(db).saveMeal(
          meal.performedOn,
          meal.name,
          meal.description,
          800,
          meal.mealType,
          id: meal.id,
        ),
      );
      await settle(tester);
      expect(
        tester
            .widget<RecordChart>(find.byType(RecordChart).first)
            .values
            .single
            .value,
        800,
      );
      await tapTraining(tester, find.text('Calendario'));
      await settle(tester);
      final today = DateTime.now(),
          prior = DateTime(today.year, today.month, today.day - 1);
      if (prior.month != today.month) {
        await tester.tap(find.byTooltip('Mes anterior'));
        await settle(tester);
      }
      await tester.tap(find.byKey(Key('day-${dateKey(prior)}')));
      await settle(tester);
      await tester.scrollUntilVisible(
        find.text('Entrenamiento para este día'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entrenamiento para este día'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('name-input')),
        'Registro de ayer',
      );
      await tester.tap(find.text('Iniciar'));
      await settle(tester);
      final activeId = await tester.runAsync(
        () => WorkoutRepository(db).watchActiveId().first,
      );
      final workout = await tester.runAsync(
        () => WorkoutRepository(db).getWorkout(activeId!),
      );
      expect(workout!.performedOn, dateKey(prior));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
  testWidgets('last real reps and lb prefill next exercise set', (
    tester,
  ) async {
    final repo = WorkoutRepository(db);
    await tester.runAsync(() async {
      final id = await repo.startWorkout('Primera');
      final e = await repo.addExercise(id, 'Press', muscleGroup: 'Pecho');
      await repo.addSet(
        e,
        repetitions: 12,
        weightGrams: milliLbToGrams(45000),
        weightMilliLb: 45000,
      );
      await repo.finishWorkout(id);
      final next = await repo.startWorkout('Segunda');
      await repo.addExercise(next, 'Press', muscleGroup: 'Pecho');
    });
    await launch(tester);
    await tester.tap(find.byKey(const Key('resume-workout')));
    await settle(tester);
    final w = (await tester.runAsync(
      () async => repo.getWorkout((await repo.activeId())!),
    ))!;
    await tapTraining(
      tester,
      find.byKey(Key('choose-exercise-${w.exercises.single.id}')),
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('quick-reps')))
          .controller!
          .text,
      '12',
    );
    await openLoad(tester);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('quick-load')))
          .controller!
          .text,
      '45',
    );
    await tester.tap(find.text('Aplicar carga'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('quick-save-set')));
    await tester.tap(find.byKey(const Key('quick-save-set')));
    await settle(tester);
    await reviewSets(tester);
    expect(find.text('12 repeticiones × 45 lb'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
