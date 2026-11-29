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
import 'package:fitness_local_first/features/routines/presentation/widgets/routine_exercise_editor_card.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/ui/muscle_group_divider.dart';

import 'support/fake_watch_bridge.dart';
import 'support/fake_reminders.dart';
import 'support/training_ui.dart';
import 'widget_test.dart' show settle;

void main() {
  late AppDatabase db;
  late RoutineRepository routines;
  late String id;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    routines = RoutineRepository(db, WorkoutRepository(db));
    id = await routines.save('Lunes / Jueves', const [
      RoutineExercise(name: 'Press de banca', group: 'Pecho', milliLb: 90000),
      RoutineExercise(name: 'Press inclinado', group: 'Pecho', milliLb: 70000),
      RoutineExercise(name: 'Remo', group: 'Espalda', milliLb: 80000),
    ]);
  });
  tearDown(() => db.close());
  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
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
    ProviderScope.containerOf(tester.element(find.byType(FitnessApp)))
        .read(routerProvider)
        .go('/routines/$id');
    await settle(tester);
    await tapTraining(tester, find.byTooltip('Editar rutina'));
  }

  List<String> visibleOrder(WidgetTester tester) => tester
      .widgetList<RoutineExerciseEditorCard>(
        find.byType(RoutineExerciseEditorCard),
      )
      .map((w) => w.exercise.name)
      .toList();

  testWidgets(
    'routine drag and move menu retain IDs, save order and divide alternating groups',
    (tester) async {
      await launch(tester);
      try {
        final original = (await tester.runAsync(() => routines.get(id)))!;
        await tapTraining(
          tester,
          find.byKey(const Key('move-routine-exercise-0')),
        );
        await tapTraining(tester, find.text('Bajar ejercicio'));
        expect(visibleOrder(tester).take(2), [
          'Press inclinado',
          'Press de banca',
        ]);
        final handle = find.byKey(const Key('drag-routine-exercise-0'));
        final target = find.byKey(const Key('drag-routine-exercise-1'));
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        final start = tester.getCenter(handle);
        final end = tester.getCenter(target) + const Offset(0, 40);
        final gesture = await tester.startGesture(start);
        await tester.pump(const Duration(milliseconds: 650));
        await gesture.moveBy(const Offset(0, 20));
        await tester.pump();
        for (var step = 1; step <= 16; step++) {
          await gesture.moveTo(Offset.lerp(start, end, step / 16)!);
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.pumpAndSettle();
        await gesture.up();
        await tester.pumpAndSettle();
        expect(visibleOrder(tester).take(2), [
          'Press de banca',
          'Press inclinado',
        ]);
        await tapTraining(
          tester,
          find.byKey(const Key('move-routine-exercise-2')),
        );
        await tapTraining(tester, find.text('Subir ejercicio'));
        await tapTraining(tester, find.byKey(const Key('save-routine')));
        final saved = (await tester.runAsync(() => routines.get(id)))!;
        expect(saved.exercises.map((e) => e.name), [
          'Press de banca',
          'Remo',
          'Press inclinado',
        ]);
        expect(saved.exercises.map((e) => e.id), [
          original.exercises[0].id,
          original.exercises[2].id,
          original.exercises[1].id,
        ]);
        expect(
          tester
              .widgetList<MuscleGroupDivider>(find.byType(MuscleGroupDivider))
              .map((w) => w.group),
          ['Pecho', 'Espalda', 'Pecho'],
        );
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'floating label stays below header and a new forearm exercise can be added',
    (tester) async {
      await launch(tester);
      try {
        final viewport = tester.getRect(
          find.byKey(const Key('routine-editor-scroll')),
        );
        final label = tester.getRect(find.text('Nombre de la rutina'));
        final header = tester.getRect(find.byType(AppBar).last);
        expect(label.top, greaterThanOrEqualTo(viewport.top));
        expect(label.top, greaterThan(header.bottom));
        await tapTraining(
          tester,
          find.byKey(const Key('add-routine-exercise')),
        );
        await tester.enterText(
          find.byKey(const Key('routine-exercise-name')),
          'Curl de muñeca',
        );
        await tapTraining(tester, find.byType(DropdownButtonFormField<String>));
        await tapTraining(tester, find.text('Antebrazo').last);
        await tapTraining(
          tester,
          find.byKey(const Key('save-routine-exercise')),
        );
        await tapTraining(tester, find.byKey(const Key('save-routine')));
        final saved = (await tester.runAsync(() => routines.get(id)))!;
        expect(saved.exercises.last.group, 'Antebrazo');
        expect(saved.exercises.last.name, 'Curl de muñeca');
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
    },
  );
}
