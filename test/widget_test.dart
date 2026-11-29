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
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 3),
  );
}

void main() {
  late AppDatabase db;
  setUp(() async {
    // Open in the real test zone before testWidgets enters FakeAsync.
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());
  testWidgets(
    'complete UI path writes SQLite and opens correct history detail',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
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
      await tester.tap(find.byKey(const Key('start-workout')));
      await tester.pumpAndSettle();
      await tapTraining(tester, find.byKey(const Key('start-custom-workout')));
      await tester.enterText(
        find.byKey(const Key('name-input')),
        'Tren superior',
      );
      await tester.tap(find.text('Iniciar'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('add-exercise')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('name-input')),
        'Press de banca',
      );
      await tester.tap(find.text('Agregar'));
      await settle(tester);
      final workout = (await tester.runAsync(
        () async =>
            WorkoutRepository(db)
                .getWorkout((await WorkoutRepository(db).activeId())!),
      ))!;
      await tapTraining(
        tester,
        find.byKey(Key('choose-exercise-${workout.exercises.single.id}')),
      );
      await tester.enterText(find.byKey(const Key('quick-reps')), '10');
      await applyLoad(tester, '22,5');
      await tester.ensureVisible(find.byKey(const Key('quick-save-set')));
      await tester.tap(find.byKey(const Key('quick-save-set')));
      await settle(tester);
      await reviewSets(tester);
      expect(find.text('10 repeticiones × 22,5 lb'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('finish-workout')));
      await tester.tap(find.byKey(const Key('finish-workout')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('confirm-finish-workout')));
      await settle(tester);
      expect(find.text('Inicio'), findsWidgets);
      await tester.tap(find.byKey(const Key('open-daily-activities')));
      await settle(tester);
      await tester.tap(find.text('Tren superior'));
      await settle(tester);
      expect(find.text('Tren superior'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('10 repeticiones'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('10 repeticiones'), findsOneWidget);
      expect(find.byKey(const Key('add-exercise')), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('existing active session can be resumed after replacing the UI', (
    tester,
  ) async {
    final repo = WorkoutRepository(db);
    final id = await tester.runAsync(() => repo.startWorkout('Pierna'));
    final exercise = await tester.runAsync(
      () => repo.addExercise(id!, 'Sentadilla'),
    );
    await tester.runAsync(
      () => repo.addSet(exercise!, repetitions: 5, weightGrams: 80000),
    );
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
    expect(find.byKey(const Key('start-workout')), findsNothing);
    await tester.tap(find.byKey(const Key('resume-workout')));
    await settle(tester);
    await reviewSets(tester);
    expect(find.text('5 repeticiones × 176,37 lb'), findsOneWidget);
    expect(
      (await tester.runAsync(() => repo.getWorkout(id!)))!.status,
      'in_progress',
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets(
    'recorded exercise layout remains usable with narrow screen and large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repo = WorkoutRepository(db);
      final id = await tester.runAsync(
        () => repo.startWorkout('Entrenamiento de fuerza'),
      );
      final exercise = await tester.runAsync(
        () => repo.addExercise(id!, 'Press de banca con barra'),
      );
      await tester.runAsync(
        () => repo.addSet(exercise!, repetitions: 10, weightGrams: 22500),
      );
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
      await tester.scrollUntilVisible(
        find.byKey(const Key('resume-workout')),
        150,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('resume-workout')));
      await settle(tester);
      await reviewSets(tester);
      await tester.scrollUntilVisible(
        find.text('10 repeticiones × 49,604 lb'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
}
