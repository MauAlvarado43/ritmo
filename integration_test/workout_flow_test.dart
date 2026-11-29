import '../test/support/training_ui.dart';

import 'package:fitness_local_first/ui/chart.dart';
import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import '../test/support/fake_watch_bridge.dart';

import 'package:fitness_local_first/features/reminders/application/providers.dart';

import '../test/support/fake_reminders.dart';

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/health.dart';
import 'package:fitness_local_first/features/nutrition/data/nutrition_repository.dart';
import 'package:fitness_local_first/features/running/application/run_tracker.dart';
import 'package:fitness_local_first/features/running/data/running_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/platform/health_connect.dart';
import 'package:fitness_local_first/platform/private_storage.dart';

import '../test/effortless_flow.dart';

import 'test_support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android: routines, quick logging, foods, reusable menus, meal time and water',
    (tester) async {
      final dir = await Directory(
        '${(await getTemporaryDirectory()).path}/ritmo-effortless-${DateTime.now().microsecondsSinceEpoch}',
      ).create();
      final file = File('${dir.path}/fitness.sqlite');
      var db = AppDatabase(NativeDatabase.createInBackground(file));
      try {
        await effortlessFlow(tester, db, (t) async {
          await t.pump(const Duration(milliseconds: 600));
          await t.pumpAndSettle();
        });
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        db = AppDatabase(NativeDatabase.createInBackground(file));
        expect(
          (await db.select(db.workoutRoutines).get()).single.name,
          'Torso cómodo',
        );
        expect((await db.select(db.workoutSets).get()).single.repetitions, 13);
        expect((await db.select(db.mealEntries).get()).length, 2);
        expect((await db.select(db.waterEntries).get()).single.amountMl, 250);
      } finally {
        FocusManager.instance.primaryFocus?.unfocus();
        await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
  testWidgets(
    'Android: save, reopen SQLite, resume, finish, and inspect history',
    (tester) async {
      expect(await (await getPrivateDatabaseDirectory()).exists(), isTrue);
      final temporary = await getTemporaryDirectory();
      final dir = await Directory(
        '${temporary.path}/fitness-test-${DateTime.now().microsecondsSinceEpoch}',
      ).create();
      final file = File('${dir.path}/fitness.sqlite');
      var db = AppDatabase(NativeDatabase.createInBackground(file));
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
              reminderSchedulerProvider.overrideWithValue(
                FakeReminderScheduler(),
              ),
            ],
            child: const FitnessApp(),
          ),
        );
        await waitFor(tester, find.byKey(const Key('start-workout')));
        await tester.tap(find.byKey(const Key('start-workout')));
        await tester.pumpAndSettle();
        await tapTraining(
          tester,
          find.byKey(const Key('start-custom-workout')),
        );
        await tester.enterText(
          find.byKey(const Key('name-input')),
          'Prueba local',
        );
        await tester.tap(find.text('Iniciar'));
        await waitFor(tester, find.byKey(const Key('add-exercise')));
        await tester.tap(find.byKey(const Key('add-exercise')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('name-input')), 'Press');
        await tester.tap(find.text('Agregar'));
        final currentId = (await WorkoutRepository(db).activeId())!;
        final workout = (await WorkoutRepository(db).getWorkout(currentId))!;
        await tapTraining(
          tester,
          find.byKey(Key('choose-exercise-${workout.exercises.single.id}')),
        );
        await tester.enterText(find.byKey(const Key('quick-reps')), '10');
        await applyLoad(tester, '22,5');
        await tester.ensureVisible(find.byKey(const Key('quick-save-set')));
        await tester.tap(find.byKey(const Key('quick-save-set')));
        await reviewSets(tester);
        await waitFor(tester, find.text('10 repeticiones × 22,5 lb'));
        final id = (await WorkoutRepository(db).watchActiveId().first)!;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        db = AppDatabase(NativeDatabase.createInBackground(file));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
              reminderSchedulerProvider.overrideWithValue(
                FakeReminderScheduler(),
              ),
            ],
            child: const FitnessApp(),
          ),
        );
        await waitFor(tester, find.byKey(const Key('resume-workout')));
        await tester.tap(find.byKey(const Key('resume-workout')));
        await reviewSets(tester);
        await waitFor(tester, find.text('10 repeticiones × 22,5 lb'));
        await tester.scrollUntilVisible(
          find.byKey(const Key('finish-workout')),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tapTraining(tester, find.byKey(const Key('finish-workout')));
        await tapTraining(
          tester,
          find.byKey(const Key('confirm-finish-workout')),
        );
        await waitFor(tester, find.byKey(const Key('open-daily-activities')));
        await tapTraining(
          tester,
          find.byKey(const Key('open-daily-activities')),
        );
        await tapTraining(tester, find.byKey(Key('activity-workout-$id')));
        await waitFor(tester, find.text('10 repeticiones'));
        await tester.ensureVisible(find.text('10 repeticiones'));
        await tester.pumpAndSettle();
        expect(
          (await WorkoutRepository(db).getWorkout(id))!.volumeGrams,
          102060,
        );
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );

  testWidgets('Android: manual run, meals and charts persist in SQLite', (
    tester,
  ) async {
    final dir = await Directory(
      '${(await getTemporaryDirectory()).path}/ritmo-daily-${DateTime.now().microsecondsSinceEpoch}',
    ).create();
    final db = AppDatabase(
      NativeDatabase.createInBackground(File('${dir.path}/daily.sqlite')),
    );
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
            reminderSchedulerProvider.overrideWithValue(
              FakeReminderScheduler(),
            ),
          ],
          child: const FitnessApp(),
        ),
      );
      await waitFor(tester, find.text('Entrenar'));
      await tester.tap(find.text('Entrenar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salir a correr'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('manual-run')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('manual-run')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('run-minutes')), '30');
      await tester.enterText(find.byKey(const Key('run-km')), '5');
      await tester.tap(find.text('Guardar carrera'));
      await waitFor(tester, find.textContaining('5,00 km ·'));
      await tester.tap(find.text('Inicio').last);
      await tester.pumpAndSettle();
      await tapTraining(tester, find.text('Comida'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add-meal')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('meal-name')),
        'Comida de prueba',
      );
      await tester.enterText(find.byKey(const Key('meal-kcal')), '650');
      await tester.tap(find.text('Guardar comida'));
      await waitFor(tester, find.text('650 kcal'));
      await tester.tap(find.text('Progreso'));
      await tester.pumpAndSettle();
      await tapTraining(tester, find.byKey(const Key('stats-food')));
      await waitFor(tester, find.byType(RecordChart));
      expect(
        tester
            .widget<RecordChart>(find.byType(RecordChart).first)
            .values
            .single
            .value,
        650,
      );
      final running = RunningRepository(db);
      final nutrition = NutritionRepository(db);
      expect((await running.watchRuns().first).single.distanceMm, 5000000);
      expect(
        (await nutrition.watchMeals().first).single.performedOn,
        dateKey(DateTime.now()),
      );
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await db.close();
      await dir.delete(recursive: true);
    }
  });

  testWidgets(
    'Android: Health Connect availability and native permission gate',
    (tester) async {
      final source = AndroidHealthSource();
      final access = await source.status();
      expect(access.grantedKinds.every(healthKinds.containsKey), isTrue);
      final now = DateTime.now(),
          start = DateTime.now().subtract(const Duration(days: 7));
      if (access.available && access.grantedKinds.contains('weight')) {
        final page = await source.readPage('weight', start, now, null);
        expect(
          page.records.every((r) => r['sourcePackage'] == samsungHealthPackage),
          isTrue,
        );
      } else {
        await expectLater(
          source.readPage('weight', start, now, null),
          throwsA(isA<PlatformException>()),
        );
      }
    },
  );

  if (const bool.fromEnvironment('GPS_TEST')) {
    testWidgets('Android: native GPS play/pause records actual emulator fixes', (
      tester,
    ) async {
      final dir = await Directory(
        '${(await getTemporaryDirectory()).path}/ritmo-gps-${DateTime.now().microsecondsSinceEpoch}',
      ).create();
      final db = AppDatabase(
        NativeDatabase.createInBackground(File('${dir.path}/gps.sqlite')),
      );
      late ProviderContainer container;
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
              reminderSchedulerProvider.overrideWithValue(
                FakeReminderScheduler(),
              ),
            ],
            child: const FitnessApp(),
          ),
        );
        await waitFor(tester, find.text('Entrenar'));
        await tester.tap(find.text('Entrenar'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Salir a correr'));
        await tester.pumpAndSettle();
        container = ProviderScope.containerOf(
          tester.element(find.byType(FitnessApp)),
        );
        await waitFor(tester, find.text('Play · GPS'));
        await tester.tap(find.byKey(const Key('run-play')));
        await waitFor(tester, find.text('Pausa'));
        for (
          var i = 0;
          i < 600 &&
              (container.read(runTrackerProvider).run?.distanceMm ?? 0) == 0;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(
          container.read(runTrackerProvider).run!.distanceMm,
          greaterThan(0),
        );
        await container.read(runTrackerProvider.notifier).pause();
        await tester.pumpAndSettle();
        final run = container.read(runTrackerProvider).run!;
        expect(run.status, 'paused');
        expect(run.elapsedMs, greaterThan(0));
        await container.read(runTrackerProvider.notifier).finish();
        expect(
          (await RunningRepository(db).getRun(run.id)).status,
          'completed',
        );
      } finally {
        try {
          await container.read(runTrackerProvider.notifier).pause();
        } catch (_) {}
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        await dir.delete(recursive: true);
      }
    });
  }
}
