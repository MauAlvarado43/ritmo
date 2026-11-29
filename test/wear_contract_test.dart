import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/features/wear/domain/wear_snapshot.dart';
import 'package:fitness_local_first/features/wear/data/wear_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

void main() {
  test('actual Kotlin/Room emulator session imports into Drift with its timer and pulse intervals', () async {
    final payload = await File('test/fixtures/watch_session_v2.json')
        .readAsString();
    final snapshot = WearSnapshot(
      payload,
      sha256.convert(utf8.encode(payload)).toString(),
    );
    final db = AppDatabase(NativeDatabase.memory());
    try {
      expect(await WearRepository(db).accept(snapshot), 'applied');
      final workout = (await WorkoutRepository(db).getWorkout(snapshot.id))!;
      expect(workout.isCompleted, true);
      expect(workout.setCount, 1);
      expect(workout.exercises.first.sets.single.loadMilliLb, 45000);
      expect(workout.elapsedMs, snapshot.session['elapsedMs']);
      expect(
        (await db.select(db.pulseWindows).get()).single.endAtMs,
        workout.completedAtMs,
      );
      expect(await WearRepository(db).accept(snapshot), 'applied');
      expect(
        (await WorkoutRepository(db).watchHistory().first).single.setCount,
        1,
      );
    } finally {
      await db.close();
    }
  });
}
