import 'dart:convert';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/workouts/domain/training_guide.dart';

class TrainingGuideRepository {
  TrainingGuideRepository(this.db, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() now;
  String key(String id) => 'training-guide:$id';
  TrainingGuide decode(LocalMetadataData? row) => row == null
      ? const TrainingGuide()
      : TrainingGuide.fromJson(jsonDecode(row.value) as Map<String, dynamic>);
  Stream<TrainingGuide> watch(String id) => (db.select(
    db.localMetadata,
  )..where((m) => m.key.equals(key(id)))).watchSingleOrNull().map(decode);
  Future<TrainingGuide> get(String id) async => decode(
    await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals(key(id)))).getSingleOrNull(),
  );
  Future<void> put(String id, TrainingGuide guide) => db
      .into(db.localMetadata)
      .insertOnConflictUpdate(
        LocalMetadataCompanion.insert(
          key: key(id),
          value: jsonEncode(guide.toJson()),
        ),
      );
  Future<void> requireLocal(String id) async {
    final r = await (db.select(
      db.wearReceipts,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (r?.state == 'applied') {
      throw const AppFailure('El reloj tiene el control de esta sesión.');
    }
  }

  Future<void> picker(String id) => db.transaction(() async {
    await requireLocal(id);
    await markExercise(id, null);
    await put(id, const TrainingGuide());
  });
  Future<void> markExercise(String id, String? exercise) async {
    final storageKey = 'exercise-windows:$id';
    final row = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals(storageKey))).getSingleOrNull();
    final windows = row == null
        ? <dynamic>[]
        : jsonDecode(row.value) as List<dynamic>;
    var at = now().millisecondsSinceEpoch;
    if (windows.isNotEmpty && (windows.last as Map)['endMs'] == null) {
      final last = windows.last as Map<String, dynamic>;
      if (at < (last['startMs'] as int)) at = last['startMs'] as int;
      last['endMs'] = at;
    }
    if (exercise != null) {
      windows.add({'exerciseId': exercise, 'startMs': at, 'endMs': null});
    }
    await db
        .into(db.localMetadata)
        .insertOnConflictUpdate(
          LocalMetadataCompanion.insert(
            key: storageKey,
            value: jsonEncode(windows),
          ),
        );
  }

  Future<void> choose(String id, String exerciseId, {bool extra = false}) =>
      db.transaction(() async {
        await requireLocal(id);
        final repo = WorkoutRepository(db, clock: now),
            workout = await repo.getWorkout(id);
        if (workout == null || workout.isCompleted) {
          throw const AppFailure('La sesión ya terminó.');
        }
        final e = workout.exercises
            .where((e) => e.id == exerciseId)
            .firstOrNull;
        if (e == null) throw const AppFailure('El ejercicio ya no existe.');
        final last = await repo.lastSet(exerciseId);
        final complete = e.targetSets != null && e.sets.length >= e.targetSets!;
        await markExercise(id, exerciseId);
        await put(
          id,
          TrainingGuide(
            phase: complete && !extra ? 'done' : 'record',
            selectedId: exerciseId,
            repetitions: last?.repetitions ?? e.targetReps ?? 10,
            milliLb: last?.loadMilliLb ?? e.defaultMilliLb ?? 0,
            extra: extra,
          ),
        );
      });
  Future<void> saveSet(String id, int repetitions, int milliLb) =>
      db.transaction(() async {
        final guide = await get(id);
        if (guide.phase != 'record' || guide.selectedId == null) {
          throw const AppFailure(
            'Esta serie ya se guardó. Elige la siguiente.',
          );
        }
        final repo = WorkoutRepository(db, clock: now);
        await repo.addSet(
          guide.selectedId!,
          repetitions: repetitions,
          weightGrams: milliLbToGrams(milliLb),
          weightMilliLb: milliLb,
        );
        final w = (await repo.getWorkout(id))!;
        final e = w.exercises.firstWhere((e) => e.id == guide.selectedId);
        final complete = e.targetSets != null && e.sets.length >= e.targetSets!;
        await put(
          id,
          TrainingGuide(
            phase: complete ? 'done' : 'rest',
            selectedId: e.id,
            repetitions: repetitions,
            milliLb: milliLb,
            restElapsedMs: w.elapsedAt(now().millisecondsSinceEpoch),
          ),
        );
      });
  Future<void> nextSet(String id) async {
    final guide = await get(id);
    if (guide.selectedId != null) await choose(id, guide.selectedId!);
  }
}
