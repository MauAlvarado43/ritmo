import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

void main() {
  // Intentionally compare different databases, each with a distinct executor.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  test('v1 to v9 preserves complete/active sessions, IDs, units, and installation identity', () async {
    final directory = await Directory.systemTemp.createTemp(
      'fitness-migration-',
    );
    final file = File('${directory.path}/v1.sqlite');
    final raw = sqlite3.open(file.path);
    raw.execute(await File('test/fixtures/schema_v1.sql').readAsString());
    raw.execute(
      "INSERT INTO local_metadata VALUES ('device_id', 'old-device')",
    );
    raw.execute(
      "INSERT INTO workout_sessions VALUES ('complete', 'Histórico', 'completed', 1000, -360, 2000, 1000, 2000, 4, 'old-device')",
    );
    raw.execute(
      "INSERT INTO workout_sessions VALUES ('active', 'En curso', 'in_progress', 3000, -360, NULL, 3000, 3000, 3, 'old-device')",
    );
    raw.execute(
      "INSERT INTO session_exercises VALUES ('exercise', 'complete', 'Press', 0, 1000)",
    );
    raw.execute(
      "INSERT INTO workout_sets VALUES ('set', 'exercise', 0, 10, 22500, 1500)",
    );
    raw.close();
    final migrated = AppDatabase(NativeDatabase(file));
    final fresh = AppDatabase(NativeDatabase.memory());
    try {
      final repo = WorkoutRepository(migrated);
      final workout = (await repo.getWorkout('complete'))!;
      expect(workout.id, 'complete');
      expect(workout.revision, 4);
      expect(workout.completedAtMs, 2000);
      expect(workout.startedOffsetMinutes, -360);
      expect(workout.exercises.single.sets.single.id, 'set');
      expect(workout.volumeGrams, 225000);
      expect(workout.performedOn, '1969-12-31');
      expect(workout.exercises.single.catalogExerciseId, isNotNull);
      expect(await repo.watchActiveId().first, 'active');
      expect((await repo.watchHistory().first).single.title, 'Histórico');
      expect(
        (await migrated.select(migrated.localMetadata).get()).single.value,
        'old-device',
      );
      final operations = await migrated
          .select(migrated.pendingOperations)
          .get();
      expect(operations.length, 2);
      for (final op in operations) {
        expect(op.baseRevision, 0);
        expect(
          op.payloadSha256,
          sha256.convert(utf8.encode(op.payloadJson)).toString(),
        );
        expect(jsonDecode(op.payloadJson)['session']['id'], op.sessionId);
      }
      expect(
        (await migrated.customSelect('PRAGMA user_version').get())
            .single
            .data
            .values
            .single,
        9,
      );
      expect(
        await migrated.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
      expect(
        (await migrated.customSelect('PRAGMA integrity_check').get())
            .single
            .data
            .values
            .single,
        'ok',
      );
      // Compare structure against a newly-created v8, independent of SQL formatting.
      for (final table in [
        'workout_sessions',
        'session_exercises',
        'workout_sets',
        'local_metadata',
        'pending_operations',
        'exercise_catalog',
        'run_sessions',
        'run_points',
        'meal_menus',
        'meal_entries',
        'heart_samples',
        'health_records',
        'health_import_jobs',
        'health_import_staging',
        'health_heart_samples',
        'personal_preferences',
        'body_measurements',
        'sleep_entries',
      ]) {
        for (final pragma in ['table_info', 'foreign_key_list', 'index_list']) {
          final actual = await migrated
              .customSelect('PRAGMA $pragma($table)')
              .get();
          final expected = await fresh
              .customSelect('PRAGMA $pragma($table)')
              .get();
          List<Map<String, Object?>> semantics(List<dynamic> rows) {
            final values = rows
                .map((r) => Map<String, Object?>.from(r.data as Map))
                .toList();
            if (pragma == 'index_list') {
              for (final row in values) {
                row.remove('seq');
              }
              values.sort(
                (a, b) => (a['name'] as String).compareTo(b['name'] as String),
              );
            }
            return values;
          }

          expect(
            semantics(actual),
            semantics(expected),
            reason: '$pragma $table',
          );
        }
      }
      // Subsequent normal writes continue from the preserved revision.
      await repo.addExercise('active', 'Remo');
      expect((await repo.getWorkout('active'))!.revision, 4);
      expect(
        (await migrated.select(migrated.pendingOperations).get()).length,
        3,
      );
    } finally {
      await migrated.close();
      await fresh.close();
      await directory.delete(recursive: true);
    }
  });

  test('future schema is rejected without resetting its database', () async {
    final directory = await Directory.systemTemp.createTemp('fitness-future-');
    final file = File('${directory.path}/future.sqlite');
    var raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 99');
    raw.execute('CREATE TABLE preserved (value TEXT NOT NULL)');
    raw.execute("INSERT INTO preserved VALUES ('keep me')");
    raw.close();
    final db = AppDatabase(NativeDatabase(file));
    try {
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(isA<StateError>()),
      );
    } finally {
      await db.close();
      raw = sqlite3.open(file.path);
      expect(raw.select('PRAGMA user_version').single.values.single, 99);
      expect(
        raw.select('SELECT value FROM preserved').single['value'],
        'keep me',
      );
      raw.close();
      await directory.delete(recursive: true);
    }
  });
}
