import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';

import 'support/fake_watch_bridge.dart';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'health_test.dart' show FakeHealthSource, healthRecord;

import 'package:fitness_local_first/app.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/health/application/health_importer.dart';
import 'package:fitness_local_first/features/health/application/providers.dart';

void main() {
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());

  testWidgets(
    'import history from Progress, retain source, chart and reimport without duplicates',
    (tester) async {
      final now = DateTime.now();
      final source = FakeHealthSource()
        ..records.add(
          healthRecord('weight', 'weight-ui', {'grams': 70500}, at: now),
        );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            watchBridgeProvider.overrideWithValue(FakeWatchBridge()),
            healthSourceProvider.overrideWithValue(source),
          ],
          child: const FitnessApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Progreso'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-health')));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(FitnessApp)),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('health-import')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('health-import')));
      await tester.pumpAndSettle();
      expect(container.read(healthImporterProvider).summary!.added, 1);
      expect(
        (await db.select(db.healthRecords).get()).single.sourcePackage,
        'com.sec.android.app.shealth',
      );
      await tester.scrollUntilVisible(
        find.text('Métrica del histórico'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Peso').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('70.5 kg'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const Key('health-import')),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('health-import')));
      await tester.pumpAndSettle();
      expect(container.read(healthImporterProvider).summary!.unchanged, 1);
      expect((await db.select(db.healthRecords).get()).length, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
}
