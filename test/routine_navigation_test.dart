import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/app/router.dart';
import 'package:fitness_local_first/data/app_database.dart'
    hide RoutineExercise;
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';
import 'package:fitness_local_first/features/reminders/application/providers.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

import 'support/fake_reminders.dart';
import 'support/fake_watch_bridge.dart';
import 'support/training_ui.dart';
import 'widget_test.dart' show settle;

void main() {
  late AppDatabase db;
  late WorkoutRepository workouts;
  late RoutineRepository routines;
  late String routine;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    workouts = WorkoutRepository(db);
    routines = RoutineRepository(db, workouts);
    routine = await routines.save('Torso', const [
      RoutineExercise(
        name: 'Press',
        group: 'Pecho',
        sets: 4,
        reps: 12,
        milliLb: 90000,
      ),
    ]);
  });
  tearDown(() => db.close());

  Future<ProviderContainer> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
    container.read(routerProvider).go('/training');
    await settle(tester);
    return container;
  }

  testWidgets(
    'routine card previews and edits the plan; empty finish confirms before closing to Home',
    (tester) async {
      final container = await launch(tester);
      await tapTraining(tester, find.byKey(Key('choose-routine-$routine')));
      expect(find.text('Detalle de rutina'), findsOneWidget);
      expect(await tester.runAsync(workouts.activeId), isNull);
      expect(find.text('4 series'), findsOneWidget);
      expect(find.text('12 repeticiones'), findsOneWidget);
      expect(find.text('90 lb'), findsOneWidget);

      await tapTraining(tester, find.byTooltip('Editar rutina'));
      await tester.enterText(
        find.byKey(const Key('routine-name')),
        'Torso editado',
      );
      await tapTraining(tester, find.text('Guardar rutina'));
      expect(find.text('Torso editado'), findsOneWidget);
      expect(await tester.runAsync(workouts.activeId), isNull);

      await tapTraining(tester, find.byKey(Key('start-routine-$routine')));
      final session = (await tester.runAsync(workouts.activeId))!;
      expect(find.byKey(const Key('apply-routine')), findsNothing);
      final pause = tester.getRect(find.byKey(const Key('pause-workout')));
      final finish = tester.getRect(find.byKey(const Key('finish-workout')));
      expect(finish.left - pause.right, greaterThanOrEqualTo(12));
      await tapTraining(tester, find.byKey(const Key('finish-workout')));
      expect(find.text('Cerrar sin guardar'), findsOneWidget);
      await tapTraining(tester, find.text('Continuar'));
      expect(await tester.runAsync(workouts.activeId), session);
      await tapTraining(tester, find.byKey(const Key('finish-workout')));
      await tapTraining(
        tester,
        find.byKey(const Key('confirm-finish-workout')),
      );
      expect(
        container.read(routerProvider).routeInformationProvider.value.uri.path,
        '/',
      );
      expect(await tester.runAsync(workouts.activeId), isNull);
      expect(
        (await tester.runAsync(() => routines.get(routine)))!.name,
        'Torso editado',
      );
      expect(
        (await tester.runAsync(() => workouts.getWorkout(session)))!
            .deletedAtMs,
        isNotNull,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'routine play starts directly; library body previews without starting',
    (tester) async {
      final container = await launch(tester);
      await tapTraining(
        tester,
        find.byKey(Key('training-start-routine-$routine')),
      );
      expect(find.text('Detalle de rutina'), findsNothing);
      final session = (await tester.runAsync(workouts.activeId))!;
      expect(
        (await tester.runAsync(() => workouts.getWorkout(session)))!.routineId,
        routine,
      );
      await tester.runAsync(() => workouts.deleteWorkout(session));
      container.read(routerProvider).go('/routines');
      await settle(tester);
      await tapTraining(tester, find.byKey(Key('routine-detail-$routine')));
      expect(find.text('Detalle de rutina'), findsOneWidget);
      expect(await tester.runAsync(workouts.activeId), isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
}
