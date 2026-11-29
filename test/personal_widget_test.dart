import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import 'support/fake_watch_bridge.dart';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/settings/data/settings_repository.dart';
import 'package:fitness_local_first/features/settings/domain/personal_settings.dart';
import 'package:fitness_local_first/features/body/data/body_repository.dart';
import 'package:fitness_local_first/features/sleep/data/sleep_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/statistics/application/providers.dart';
import 'package:fitness_local_first/ui/chart.dart';

import 'widget_test.dart' show settle;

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

  Future<void> visible(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'settings persist, profile personalizes home, and preferred range affects real statistics',
    (tester) async {
      await launch(tester);
      expect(find.byIcon(Icons.lock_outline), findsNothing);
      await tester.tap(find.byKey(const Key('open-settings')));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('profile-name')), 'Mau');
      await tester.enterText(
        find.byKey(const Key('profile-goal')),
        'Fuerza y constancia',
      );
      await visible(tester, find.byKey(const Key('profile-kcal')));
      await tester.enterText(find.byKey(const Key('profile-kcal')), '2400');
      await visible(tester, find.byKey(const Key('settings-days')));
      await tester.tap(find.byKey(const Key('settings-days')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('90 días').last);
      await tester.pumpAndSettle();
      await visible(tester, find.byKey(const Key('save-settings')));
      await tester.tap(find.byKey(const Key('save-settings')));
      await settle(tester);
      final settings = await tester.runAsync(
        () => SettingsRepository(db).load(),
      );
      expect(settings!.name, 'Mau');
      expect(settings.dailyKcal, 2400);
      expect(settings.statsDays, 90);
      await tester.tap(find.text('Inicio'));
      await settle(tester);
      expect(find.text('Hola, Mau.'), findsOneWidget);
      await tester.tap(find.text('Progreso'));
      await settle(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(FitnessApp)),
      );
      expect(container.read(statsRangeProvider), 90);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'measurements use a past selected date, plot real values, and are reachable from health',
    (tester) async {
      await launch(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(FitnessApp)),
      );
      container
          .read(selectedDayProvider.notifier)
          .select(DateTime(2024, 6, 10));
      await visible(tester, find.text('Peso y cintura'));
      await tester.tap(find.text('Peso y cintura'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('add-measurement')));
      await tester.pumpAndSettle();
      expect(find.textContaining('10 de junio'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('body-weight')), '80,5');
      await tester.enterText(find.byKey(const Key('body-waist')), '85,5');
      await tester.tap(find.byKey(const Key('save-measurement')));
      await settle(tester);
      final measurement = await tester.runAsync(
        () async => (await BodyRepository(db).watch().first).single,
      );
      expect(measurement!.day, '2024-06-10');
      expect(measurement.weightGrams, 80500);
      expect(measurement.waistMm, 855);
      final chart = tester.widget<RecordChart>(find.byType(RecordChart));
      expect(chart.values.single.day, '2024-06-10');
      expect(chart.values.single.value, 80.5);
      await visible(tester, find.byTooltip('Editar medición'));
      await tester.tap(find.byTooltip('Editar medición'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('body-weight')), '80');
      await tester.tap(find.byKey(const Key('save-measurement')));
      await settle(tester);
      expect(
        tester
            .widget<RecordChart>(find.byType(RecordChart))
            .values
            .single
            .value,
        80,
      );
      expect(
        (await tester.runAsync(() => BodyRepository(db).watch().first))!.length,
        1,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'sleep saves a confirmed real interval and multiple muscle groups persist in a single session',
    (tester) async {
      await tester.runAsync(
        () =>
            SettingsRepository(db)
                .save(const PersonalSettings(defaultFocus: 'Pecho')),
      );
      await launch(tester);
      final wake = DateTime.now().subtract(const Duration(hours: 1));
      await tester.runAsync(
        () =>
            SleepRepository(db)
                .save(wake.subtract(const Duration(hours: 8)), wake),
      );
      ProviderScope.containerOf(tester.element(find.byType(FitnessApp)))
          .read(selectedDayProvider.notifier)
          .select(wake);
      await tester.tap(find.text('Sueño'));
      await settle(tester);
      expect(find.byKey(const Key('add-sleep')), findsNothing);
      await visible(tester, find.text('Registro local anterior'));
      await tester.tap(find.text('Registro local anterior'));
      await tester.pumpAndSettle();
      await visible(tester, find.text('Corregir horario'));
      await tester.tap(find.text('Corregir horario'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('sleep-notes')),
        'Registro confirmado',
      );
      await tester.tap(find.byKey(const Key('save-sleep')));
      await settle(tester);
      final row = await tester.runAsync(
        () async => (await SleepRepository(db).watch().first).single,
      );
      expect(row!.durationMs, closeTo(8 * 3600000, 60000));
      expect(row.notes, 'Registro confirmado');
      await tester.tap(find.text('Entrenar'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('start-custom-workout')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('name-input')),
        'Torso completo',
      );
      await tester.ensureVisible(find.byKey(const Key('muscle-Espalda')));
      await tester.tap(find.byKey(const Key('muscle-Espalda')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('muscle-Hombros')));
      await tester.tap(find.byKey(const Key('muscle-Hombros')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Iniciar'));
      await settle(tester);
      final active = await tester.runAsync(
        () => WorkoutRepository(db).watchActiveId().first,
      );
      final workout = await tester.runAsync(
        () => WorkoutRepository(db).getWorkout(active!),
      );
      expect(workout!.focus, 'Pecho + Espalda + Hombros');
      expect(workout.focus, contains('Hombros'));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
}
