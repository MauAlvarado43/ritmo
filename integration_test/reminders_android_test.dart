import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import '../test/support/fake_watch_bridge.dart';

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/app/router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/reminders/application/providers.dart';
import 'package:fitness_local_first/features/reminders/domain/reminder.dart';
import 'package:fitness_local_first/platform/reminders.dart';

/// Requires notifications granted and tapping the posted notification on Android.
/// Native scheduling settings are restored; personal SQLite is never opened.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android: enable local reminder, edit time, post notification and open today from its tap',
    (tester) async {
      final channel = AndroidReminderScheduler.channel;
      final original = await channel.invokeListMethod<dynamic>('configuration');
      final restore = original == null || original.isEmpty
          ? [
              for (final kind in ReminderKind.values)
                DailyReminder(
                  kind: kind,
                  enabled: false,
                  minuteOfDay: kind.defaultMinute,
                ).toPlatform(),
            ]
          : original;
      final dir = await Directory(
        '${(await getTemporaryDirectory()).path}/ritmo-reminders-${DateTime.now().microsecondsSinceEpoch}',
      ).create();
      final db = AppDatabase(
        NativeDatabase.createInBackground(File('${dir.path}/fitness.sqlite')),
      );
      try {
        expect(
          (await AndroidReminderScheduler().status()).allowed,
          true,
          reason: 'Grant notifications before this native acceptance test.',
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
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        final container = ProviderScope.containerOf(
          tester.element(find.byType(FitnessApp)),
        );
        container.read(routerProvider).go('/settings/reminders');
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('reminder-water')));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('reminder-time-water')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('reminder-hour')), '18');
        await tester.enterText(find.byKey(const Key('reminder-minute')), '25');
        await tester.tap(find.byKey(const Key('save-reminder-time')));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        await container.read(reminderSyncProvider.notifier).refresh();
        final native = (await channel.invokeListMethod<dynamic>(
          'configuration',
        ))!.cast<Map>();
        final water = native.singleWhere((r) => r['id'] == 'water');
        expect(water['enabled'], true);
        expect(water['minuteOfDay'], 18 * 60 + 25);
        container
            .read(selectedDayProvider.notifier)
            .select(DateTime(2024, 6, 10));
        await tester.tap(find.byKey(const Key('test-reminder-water')));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        // The host inspects dumpsys alarm/notification and taps the system tray.
        debugPrint(
          'REMINDER_NOTIFICATION_READY: tap Recuerda registrar tu agua',
        );
        for (
          var i = 0;
          i < 450 &&
              container
                      .read(routerProvider)
                      .routeInformationProvider
                      .value
                      .uri
                      .path !=
                  '/water';
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(
          container
              .read(routerProvider)
              .routeInformationProvider
              .value
              .uri
              .path,
          '/water',
        );
        expect(container.read(selectedDayProvider).year, DateTime.now().year);
        for (
          var i = 0;
          i < 100 && find.text('Agua del día').evaluate().isEmpty;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        expect(find.text('Agua del día'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        await channel.invokeMethod<void>('configure', restore);
        await dir.delete(recursive: true);
      }
    },
  );
}
