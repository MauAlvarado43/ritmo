import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/features/reminders/application/providers.dart';
import 'package:fitness_local_first/features/reminders/data/reminder_repository.dart';
import 'package:fitness_local_first/features/reminders/domain/reminder.dart';

import 'support/fake_reminders.dart';

void main() {
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());
  test('reminders start disabled and save validated hours without duplicating categories', () async {
    final repo = ReminderRepository(db);
    expect((await repo.load()).every((r) => !r.enabled), true);
    expect(await db.select(db.localReminders).get(), isEmpty);
    await repo.save(ReminderKind.water, true, 20 * 60 + 15);
    await repo.save(ReminderKind.water, false, 7 * 60);
    expect((await db.select(db.localReminders).get()).length, 1);
    final row = (await repo.watch().first).firstWhere(
      (r) => r.kind == ReminderKind.water,
    );
    expect(row.minuteOfDay, 420);
    expect(row.enabled, false);
    await expectLater(
      repo.save(ReminderKind.food, true, 1440),
      throwsA(isA<AppFailure>()),
    );
  });
  test('permission is requested only by enabling and refusal does not enable the reminder', () async {
    final scheduler = FakeReminderScheduler()
      ..allowed = false
      ..grant = false;
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        reminderSchedulerProvider.overrideWithValue(scheduler),
      ],
    );
    try {
      final sync = container.read(reminderSyncProvider.notifier);
      await sync.refresh();
      expect(scheduler.requests, 0);
      final water = (await ReminderRepository(
        db,
      ).load()).firstWhere((r) => r.kind == ReminderKind.water);
      await sync.save(water, minute: 120);
      expect(scheduler.requests, 0);
      await expectLater(
        sync.save(water, enabled: true),
        throwsA(isA<AppFailure>()),
      );
      expect(scheduler.requests, 1);
      expect(
        (await ReminderRepository(db).load()).every((r) => !r.enabled),
        true,
      );
      scheduler.grant = true;
      await sync.save(water, enabled: true, minute: 900);
      expect(
        scheduler.configured
            .firstWhere((r) => r.kind == ReminderKind.water)
            .minuteOfDay,
        900,
      );
      await sync.save(
        DailyReminder(
          kind: ReminderKind.water,
          enabled: true,
          minuteOfDay: 900,
        ),
        enabled: false,
      );
      expect(scheduler.configured.every((r) => !r.enabled), true);
    } finally {
      container.dispose();
    }
  });
  test(
    'scheduling failures keep settings and can be retried on app resume',
    () async {
      final scheduler = FakeReminderScheduler()..fail = true;
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          reminderSchedulerProvider.overrideWithValue(scheduler),
        ],
      );
      try {
        final sync = container.read(reminderSyncProvider.notifier);
        final food = (await ReminderRepository(db).load()).first;
        await expectLater(
          sync.save(food, enabled: true, minute: 13 * 60),
          throwsA(isA<AppFailure>()),
        );
        expect(container.read(reminderSyncProvider), isNotNull);
        expect((await ReminderRepository(db).load()).first.enabled, true);
        scheduler.fail = false;
        await sync.refresh();
        expect(container.read(reminderSyncProvider), isNull);
        expect(scheduler.configured.first.enabled, true);
        expect(scheduler.configured.first.minuteOfDay, 13 * 60);
      } finally {
        container.dispose();
      }
    },
  );
}
