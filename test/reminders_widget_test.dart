import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import 'support/fake_watch_bridge.dart';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/app/router.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/reminders/application/providers.dart';
import 'package:fitness_local_first/features/reminders/data/reminder_repository.dart';
import 'package:fitness_local_first/features/reminders/domain/reminder.dart';

import 'support/fake_reminders.dart';
import 'widget_test.dart' show settle;

void main() {
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());
  testWidgets(
    'settings open reminders, enable with permission, choose a time and send a test',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final scheduler = FakeReminderScheduler()..allowed = false;
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
              reminderSchedulerProvider.overrideWithValue(scheduler),
            ],
            child: const FitnessApp(),
          ),
        );
        await settle(tester);
        final container = ProviderScope.containerOf(
          tester.element(find.byType(FitnessApp)),
        );
        container.read(routerProvider).go('/settings');
        await settle(tester);
        await tester.scrollUntilVisible(
          find.byKey(const Key('open-reminders')),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('open-reminders')));
        await settle(tester);
        expect(scheduler.requests, 0);
        await tester.tap(find.byKey(const Key('reminder-water')));
        await settle(tester);
        expect(scheduler.requests, 1);
        expect(
          (await tester.runAsync(() => ReminderRepository(db).load()))!
              .firstWhere((r) => r.kind == ReminderKind.water)
              .enabled,
          true,
        );
        await tester.tap(find.byKey(const Key('reminder-time-water')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('reminder-hour')), '18');
        await tester.enterText(find.byKey(const Key('reminder-minute')), '25');
        await tester.tap(find.byKey(const Key('save-reminder-time')));
        await settle(tester);
        expect(
          (await tester.runAsync(() => ReminderRepository(db).load()))!
              .firstWhere((r) => r.kind == ReminderKind.water)
              .minuteOfDay,
          18 * 60 + 25,
        );
        await tester.tap(find.byKey(const Key('test-reminder-water')));
        await settle(tester);
        expect(scheduler.tested, [ReminderKind.water]);
        await tester.tap(find.byKey(const Key('reminder-water')));
        await settle(tester);
        expect(scheduler.configured.every((r) => !r.enabled), true);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
    },
  );
}
