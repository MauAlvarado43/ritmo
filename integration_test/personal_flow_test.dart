import '../test/support/training_ui.dart';

import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import '../test/support/fake_watch_bridge.dart';

import 'package:fitness_local_first/features/reminders/application/providers.dart';

import '../test/support/fake_reminders.dart';

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/features/settings/data/settings_repository.dart';
import 'package:fitness_local_first/features/body/data/body_repository.dart';
import 'package:fitness_local_first/features/sleep/data/sleep_repository.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

import 'test_support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android: profile, dated measurements, sleep and multiple groups survive reopening',
    (tester) async {
      final dir = await Directory(
        '${(await getTemporaryDirectory()).path}/ritmo-personal-${DateTime.now().microsecondsSinceEpoch}',
      ).create();
      final file = File('${dir.path}/personal.sqlite');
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
        await waitFor(tester, find.byKey(const Key('open-settings')));
        await tester.tap(find.byKey(const Key('open-settings')));
        await waitFor(tester, find.byKey(const Key('profile-name')));
        await tester.enterText(
          find.byKey(const Key('profile-name')),
          'Perfil de prueba',
        );
        await tester.scrollUntilVisible(
          find.byKey(const Key('save-settings')),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('save-settings')));
        await waitFor(tester, find.text('Perfil y ajustes guardados.'));
        await tapReady(tester, find.text('Inicio').last);
        await tester.pumpAndSettle();
        await waitFor(tester, find.byKey(const Key('open-daily-activities')));
        final container = ProviderScope.containerOf(
          tester.element(find.byType(FitnessApp)),
        );
        container
            .read(selectedDayProvider.notifier)
            .select(DateTime(2024, 6, 10));
        await tapTraining(tester, find.text('Peso y cintura'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('add-measurement')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('body-weight')), '80,5');
        await tester.enterText(find.byKey(const Key('body-waist')), '85,5');
        // Wait for Android's IME resize before targeting the fixed footer.
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        await tapReady(tester, find.byKey(const Key('save-measurement')));
        await waitFor(tester, find.text('80,5 kg'));
        await SleepRepository(db)
            .save(DateTime(2024, 6, 9, 22), DateTime(2024, 6, 10, 6));
        await tapReady(tester, find.text('Inicio').last);
        await tester.pumpAndSettle();
        await tapTraining(tester, find.text('Sueño'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('add-sleep')), findsNothing);
        await tapTraining(tester, find.text('Registro local anterior'));
        await tapTraining(tester, find.text('Corregir horario'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('sleep-notes')),
          'Registro de prueba',
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        await tapReady(tester, find.byKey(const Key('save-sleep')));
        await waitFor(tester, find.text('8 h 0 min'));
        await tester.tap(find.text('Entrenar'));
        await tester.pumpAndSettle();
        await tapTraining(
          tester,
          find.byKey(const Key('start-custom-workout')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('name-input')), 'Torso');
        for (final group in ['Pecho', 'Espalda', 'Hombros']) {
          await tester.ensureVisible(find.byKey(Key('muscle-$group')));
          await tester.tap(find.byKey(Key('muscle-$group')));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('Iniciar'));
        await waitFor(tester, find.byKey(const Key('add-exercise')));
        final id = (await WorkoutRepository(db).watchActiveId().first)!;
        final profileId = (await SettingsRepository(db).load()).id;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        db = AppDatabase(NativeDatabase.createInBackground(file));
        expect((await SettingsRepository(db).load()).id, profileId);
        expect((await SettingsRepository(db).load()).name, 'Perfil de prueba');
        expect(
          (await BodyRepository(db).watch().first).single.day,
          '2024-06-10',
        );
        expect((await BodyRepository(db).watch().first).single.waistMm, 855);
        expect(
          (await SleepRepository(db).watch().first).single.wakeDay,
          '2024-06-10',
        );
        expect(
          (await WorkoutRepository(db).getWorkout(id))!.focus,
          'Pecho + Espalda + Hombros',
        );
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
}
