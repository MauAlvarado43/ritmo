import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fitness_local_first/data/app_database.dart';

import '../test/reuse_delete_flow.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android: choose a reusable routine from new workout and delete active/completed workouts and runs',
    (tester) async {
      final dir = await Directory(
        '${(await getTemporaryDirectory()).path}/ritmo-reuse-${DateTime.now().microsecondsSinceEpoch}',
      ).create();
      final file = File('${dir.path}/fitness.sqlite');
      var db = AppDatabase(NativeDatabase.createInBackground(file));
      try {
        await reuseDeleteFlow(tester, db, (t) async {
          await t.pump(const Duration(milliseconds: 600));
          await t.pumpAndSettle();
        });
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        db = AppDatabase(NativeDatabase.createInBackground(file));
        expect(
          (await db.select(db.workoutRoutines).get()).single.name,
          'Torso reutilizable',
        );
        expect(
          (await db.select(db.workoutSessions).get()).every(
            (w) => w.deletedAtMs != null,
          ),
          true,
        );
        expect(
          (await db.select(db.runSessions).get()).single.deletedAtMs,
          isNotNull,
        );
        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
}
