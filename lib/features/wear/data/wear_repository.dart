import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/wear/domain/wear_snapshot.dart';
import 'package:fitness_local_first/features/wear/data/wear_catalog.dart';
import 'package:fitness_local_first/features/wear/data/wear_control_repository.dart';
import 'package:fitness_local_first/features/workouts/domain/training_guide.dart';
import 'package:fitness_local_first/features/workouts/data/training_guide_repository.dart';

class WearRepository {
  WearRepository(this.db);
  final AppDatabase db;
  Stream<List<WearReceipt>> watchReceipts() =>
      db.select(db.wearReceipts).watch();
  Future<String> catalog() => db.transaction(() async {
    final routines = await db.select(db.workoutRoutines).get();
    final repo = RoutineRepository(db, WorkoutRepository(db));
    final result = <Map<String, Object?>>[];
    for (final r in routines) {
      final routine = await repo.get(r.id);
      final exercises = <Map<String, Object?>>[];
      for (final e in routine.exercises) {
        final last = await db
            .customSelect(
              '''SELECT w.repetitions, w.weight_milli_lb, w.weight_grams, w.recorded_at_ms FROM workout_sets w
          JOIN session_exercises e ON e.id=w.exercise_id JOIN workout_sessions s ON s.id=e.session_id
          JOIN exercise_catalog c ON c.id=e.catalog_exercise_id
          WHERE s.deleted_at_ms IS NULL AND c.normalized_name=? AND e.muscle_group=?
          ORDER BY w.recorded_at_ms DESC, w.position DESC, w.id DESC LIMIT 1''',
              variables: [
                Variable(normalizedExercise(e.name)),
                Variable(e.group),
              ],
            )
            .get();
        exercises.add({
          'id': e.id,
          'name': e.name,
          'muscleGroup': e.group,
          'targetSets': e.sets,
          'targetReps': e.reps,
          'defaultMilliLb': e.milliLb,
          if (last.isNotEmpty)
            'lastRecordedAtMs': last.single.read<int>('recorded_at_ms'),
          if (last.isNotEmpty) 'lastReps': last.single.read<int>('repetitions'),
          if (last.isNotEmpty)
            'lastMilliLb':
                last.single.readNullable<int>('weight_milli_lb') ??
                gramsToMilliLb(last.single.read<int>('weight_grams')),
        });
      }
      result.add({
        'id': routine.id,
        'name': routine.name,
        'exercises': exercises,
      });
    }
    final controls = WearControlRepository(db),
        active = await controls.phoneSession();
    return jsonEncode({
      'version': 2,
      'routines': result,
      ...await wearDailyCatalog(db),
      'activeSession': active,
      'handoffToPhone': await controls.pendingPhoneHandoff(
        (active?['session'] as Map?)?['id'] as String?,
      ),
    });
  });

  /// null means no ACK: retain the source in Room until conflict resolves.
  Future<String?> accept(WearSnapshot snapshot) => db.transaction(() async {
    final old = await (db.select(
      db.wearReceipts,
    )..where((r) => r.id.equals(snapshot.id))).getSingleOrNull();
    if (old != null && ['workout', 'run'].contains(old.kind)) {
      final before = (jsonDecode(old.payloadJson) as Map)['session'] as Map;
      final previousGeneration = before['ownerGeneration'] as int? ?? 0;
      final incomingGeneration =
          snapshot.session['ownerGeneration'] as int? ?? 0;
      if (incomingGeneration < previousGeneration) return 'applied';
      final previousOwner = old.state == 'phone_owned' ? 'phone' : 'watch';
      final incomingOwner = snapshot.session['owner'] as String? ?? 'watch';
      if (incomingGeneration == previousGeneration &&
          incomingOwner != previousOwner) {
        WearSnapshot.invalid();
      }
      if (incomingGeneration > previousGeneration &&
          !(previousOwner == 'watch' &&
              incomingOwner == 'phone' &&
              incomingGeneration == previousGeneration + 1)) {
        WearSnapshot.invalid();
      }
      if (incomingGeneration > previousGeneration) {
        final pending = await WearControlRepository(db)
            .pendingPhoneHandoff(snapshot.id);
        if (pending == null ||
            pending['ownerGeneration'] != previousGeneration ||
            snapshot.session['writerDeviceId'] !=
                await WearControlRepository(db).device()) {
          WearSnapshot.invalid();
        }
      }
      if (incomingOwner == 'watch' &&
          before['writerDeviceId'] != null &&
          before['writerDeviceId'] != snapshot.session['writerDeviceId']) {
        WearSnapshot.invalid();
      }
    }
    if (old != null) {
      final prior = (jsonDecode(old.payloadJson) as Map)['session'] as Map;
      if (old.kind != snapshot.kind ||
          prior['originDeviceId'] != snapshot.session['originDeviceId'] ||
          prior['startedAtMs'] != snapshot.session['startedAtMs'] ||
          prior['performedOn'] != snapshot.session['performedOn']) {
        WearSnapshot.invalid();
      }
    }
    if (old != null && old.state == 'discarded') return 'discarded';
    if (old != null && snapshot.revision < old.revision) {
      return old.state == 'applied' ? 'applied' : null;
    }
    if (old != null &&
        snapshot.revision == old.revision &&
        old.sha256 != snapshot.hash) {
      WearSnapshot.invalid();
    }
    if (old != null &&
        ['applied', 'phone_owned'].contains(old.state) &&
        old.revision == snapshot.revision) {
      return 'applied';
    }
    final s = snapshot.session;
    var state = 'applied';
    if (s['deletedAtMs'] != null) {
      if (snapshot.kind == 'workout') {
        final existing = await (db.select(
          db.workoutSessions,
        )..where((r) => r.id.equals(snapshot.id))).getSingleOrNull();
        if (existing != null &&
            existing.originDeviceId != s['originDeviceId']) {
          WearSnapshot.invalid();
        }
        if (existing != null) {
          await WorkoutRepository(db).deleteWorkout(snapshot.id);
        }
      } else {
        final existing = await (db.select(
          db.runSessions,
        )..where((r) => r.id.equals(snapshot.id))).getSingleOrNull();
        if (existing != null && old == null) WearSnapshot.invalid();
        await (db.update(
          db.runSessions,
        )..where((r) => r.id.equals(snapshot.id))).write(
          RunSessionsCompanion(deletedAtMs: Value(s['deletedAtMs'] as int)),
        );
      }
      state = 'discarded';
    } else if (snapshot.kind == 'workout') {
      final existing = await (db.select(
        db.workoutSessions,
      )..where((r) => r.id.equals(snapshot.id))).getSingleOrNull();
      if (existing != null && existing.originDeviceId != s['originDeviceId']) {
        WearSnapshot.invalid();
      }
      if (existing?.deletedAtMs != null) return 'discarded';
      final active = await WorkoutRepository(db).activeId();
      if (!snapshot.complete && active != null && active != snapshot.id) {
        state = 'conflict';
      } else {
        if (existing != null) {
          if (existing.status == 'completed' && !snapshot.complete) {
            WearSnapshot.invalid();
          }
          final previous = (await WorkoutRepository(db)
              .getWorkout(snapshot.id))!;
          final incoming = s['exercises'] as List;
          if (incoming.length != previous.exercises.length) {
            WearSnapshot.invalid();
          }
          for (var i = 0; i < incoming.length; i++) {
            final before = previous.exercises[i], after = incoming[i] as Map;
            if (before.id != after['id'] ||
                before.name != after['name'] ||
                before.muscleGroup != after['muscleGroup']) {
              WearSnapshot.invalid();
            }
            final sets = after['sets'] as List;
            if (sets.length < before.sets.length) WearSnapshot.invalid();
            for (var j = 0; j < before.sets.length; j++) {
              final a = before.sets[j], b = sets[j] as Map;
              if (a.id != b['id'] ||
                  a.repetitions != b['repetitions'] ||
                  a.loadMilliLb != b['weightMilliLb'] ||
                  a.recordedAtMs != b['recordedAtMs']) {
                WearSnapshot.invalid();
              }
            }
          }
        }
        // A foreign UUID collision must never replace another session's children.
        for (final e in s['exercises'] as List) {
          final row = await (db.select(
            db.sessionExercises,
          )..where((r) => r.id.equals(e['id'] as String))).getSingleOrNull();
          if (row != null && row.sessionId != snapshot.id) {
            WearSnapshot.invalid();
          }
          for (final set in e['sets'] as List) {
            final row =
                await (db.select(db.workoutSets)
                      ..where((r) => r.id.equals(set['id'] as String)))
                    .getSingleOrNull();
            if (row != null && row.exerciseId != e['id']) {
              WearSnapshot.invalid();
            }
          }
        }
        await db
            .into(db.workoutSessions)
            .insertOnConflictUpdate(
              WorkoutSessionsCompanion.insert(
                id: snapshot.id,
                title: s['title'] as String,
                status: s['status'] as String,
                startedAtMs: s['startedAtMs'] as int,
                startedOffsetMinutes: s['startedOffsetMinutes'] as int,
                completedAtMs: Value(s['completedAtMs'] as int?),
                createdAtMs: s['createdAtMs'] as int,
                updatedAtMs: s['updatedAtMs'] as int,
                revision: snapshot.revision,
                originDeviceId: s['originDeviceId'] as String,
                performedOn: Value(s['performedOn'] as String),
                focus: Value(s['focus'] as String),
                elapsedMs: Value(s['elapsedMs'] as int),
                timerStartedAtMs: Value(s['timerStartedAtMs'] as int?),
                routineId: Value(s['routineId'] as String?),
              ),
            );
        // Snapshot application and receipt are one atomic SQLite transaction.
        for (final e in s['exercises'] as List) {
          var catalog =
              await (db.select(db.exerciseCatalog)..where(
                    (c) =>
                        c.normalizedName.equals(
                          normalizedExercise(e['name'] as String),
                        ) &
                        c.muscleGroup.equals(e['muscleGroup'] as String),
                  ))
                  .getSingleOrNull();
          if (catalog == null) {
            final id = const Uuid().v4();
            await db
                .into(db.exerciseCatalog)
                .insert(
                  ExerciseCatalogCompanion.insert(
                    id: id,
                    name: e['name'] as String,
                    normalizedName: normalizedExercise(e['name'] as String),
                    muscleGroup: e['muscleGroup'] as String,
                  ),
                );
            catalog = await (db.select(
              db.exerciseCatalog,
            )..where((c) => c.id.equals(id))).getSingle();
          }
          await db
              .into(db.sessionExercises)
              .insertOnConflictUpdate(
                SessionExercisesCompanion.insert(
                  id: e['id'] as String,
                  sessionId: snapshot.id,
                  name: e['name'] as String,
                  position: e['position'] as int,
                  createdAtMs: e['createdAtMs'] as int,
                  muscleGroup: Value(e['muscleGroup'] as String),
                  catalogExerciseId: Value(catalog.id),
                  targetSets: Value(e['targetSets'] as int?),
                  targetReps: Value(e['targetReps'] as int?),
                  defaultMilliLb: Value(e['defaultMilliLb'] as int),
                ),
              );
          for (final set in e['sets'] as List) {
            await db
                .into(db.workoutSets)
                .insertOnConflictUpdate(
                  WorkoutSetsCompanion.insert(
                    id: set['id'] as String,
                    exerciseId: e['id'] as String,
                    position: set['position'] as int,
                    repetitions: set['repetitions'] as int,
                    weightGrams: set['weightGrams'] as int,
                    recordedAtMs: set['recordedAtMs'] as int,
                    weightMilliLb: Value(set['weightMilliLb'] as int),
                  ),
                );
          }
        }
      }
    } else {
      final existing = await (db.select(
        db.runSessions,
      )..where((r) => r.id.equals(snapshot.id))).getSingleOrNull();
      if (existing?.deletedAtMs != null) return 'discarded';
      if (existing != null && old == null) WearSnapshot.invalid();
      final active =
          await (db.select(db.runSessions)..where(
                (r) =>
                    r.status.isNotValue('completed') &
                    r.deletedAtMs.isNull() &
                    r.id.isNotValue(snapshot.id),
              ))
              .get();
      if (existing?.status == 'completed' && !snapshot.complete) {
        WearSnapshot.invalid();
      }
      if (!snapshot.complete && active.isNotEmpty) {
        state = 'conflict';
      } else {
        await db
            .into(db.runSessions)
            .insertOnConflictUpdate(
              RunSessionsCompanion.insert(
                id: snapshot.id,
                performedOn: s['performedOn'] as String,
                source: 'manual',
                status: snapshot.complete
                    ? 'completed'
                    : s['timerStartedAtMs'] == null
                    ? 'paused'
                    : 'running',
                timerStartedAtMs: Value(s['timerStartedAtMs'] as int?),
                elapsedMs: s['elapsedMs'] as int,
                distanceMm: s['distanceMm'] as int,
                createdAtMs: s['startedAtMs'] as int,
                checkpointAtMs: s['updatedAtMs'] as int,
              ),
            );
      }
    }
    if (state == 'applied') {
      final selected = s['selectedExerciseId'] as String?;
      final e = (s['exercises'] as List? ?? [])
          .where((e) => e['id'] == selected)
          .firstOrNull;
      await TrainingGuideRepository(db).put(
        snapshot.id,
        TrainingGuide(
          phase: s['uiPhase'] as String? ?? 'pick',
          selectedId: selected,
          repetitions: e?['lastReps'] as int? ?? e?['targetReps'] as int? ?? 10,
          milliLb:
              e?['lastMilliLb'] as int? ?? e?['defaultMilliLb'] as int? ?? 0,
          restElapsedMs: s['restElapsedMs'] as int? ?? 0,
          extra: s['extraSet'] == true,
        ),
      );
      if (s['exerciseWindows'] != null) {
        await db
            .into(db.localMetadata)
            .insertOnConflictUpdate(
              LocalMetadataCompanion.insert(
                key: 'exercise-windows:${snapshot.id}',
                value: jsonEncode(s['exerciseWindows']),
              ),
            );
      }
      final segments = List<Map>.from(s['segments'] as List? ?? []);
      if (s['timerStartedAtMs'] != null && s['currentSegmentId'] != null) {
        segments.add({
          'id': s['currentSegmentId'],
          'startAtMs': s['timerStartedAtMs'],
          'endAtMs': s['updatedAtMs'],
        });
      }
      if (s['owner'] == 'phone') {
        state = 'phone_owned';
        await (db.delete(
          db.localMetadata,
        )..where((m) => m.key.equals('handoff-to-phone:${snapshot.id}'))).go();
      }
      for (final segment in segments) {
        final prior =
            await (db.select(db.pulseWindows)
                  ..where((w) => w.id.equals(segment['id'] as String)))
                .getSingleOrNull();
        if (prior != null &&
            (prior.activityId != snapshot.id ||
                prior.startAtMs != segment['startAtMs'])) {
          WearSnapshot.invalid();
        }
        await db
            .into(db.pulseWindows)
            .insertOnConflictUpdate(
              PulseWindowsCompanion.insert(
                id: segment['id'] as String,
                activityId: snapshot.id,
                activityKind: snapshot.kind,
                startAtMs: segment['startAtMs'] as int,
                endAtMs: Value(segment['endAtMs'] as int),
              ),
            );
      }
    }
    await db
        .into(db.wearReceipts)
        .insertOnConflictUpdate(
          WearReceiptsCompanion.insert(
            id: snapshot.id,
            revision: snapshot.revision,
            payloadJson: snapshot.payload,
            sha256: snapshot.hash,
            state: state,
            kind: snapshot.kind,
          ),
        );
    return ['applied', 'phone_owned', 'discarded'].contains(state)
        ? (state == 'phone_owned' ? 'applied' : state)
        : null;
  });
  Future<void> discard(String id) async {
    await (db.update(db.wearReceipts)
          ..where((r) => r.id.equals(id) & r.state.equals('conflict')))
        .write(const WearReceiptsCompanion(state: Value('discarded')));
  }

  Future<bool> controlledByWatch(String id) async =>
      (await (db.select(
        db.wearReceipts,
      )..where((r) => r.id.equals(id))).getSingleOrNull())?.state ==
      'applied';
}
