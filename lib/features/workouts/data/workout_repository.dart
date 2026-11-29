import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/validation.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/workout.dart';

class WorkoutRepository {
  WorkoutRepository(this.db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() _clock;
  static const _uuid = Uuid();

  Future<String> _deviceId() async {
    final row = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals('device_id'))).getSingleOrNull();
    if (row != null) return row.value;
    final id = _uuid.v4();
    await db
        .into(db.localMetadata)
        .insert(LocalMetadataCompanion.insert(key: 'device_id', value: id));
    return id;
  }

  Future<String> startWorkout(
    String title, {
    DateTime? day,
    String focus = 'General',
    String? routineId,
  }) async {
    final validTitle = validateName(title, 'El nombre');
    final validFocus = focus.trim();
    if (validFocus.isEmpty ||
        !validFocus.split(' + ').every(muscleGroups.contains)) {
      throw const AppFailure('Elige grupos musculares válidos.');
    }
    return db.transaction(() async {
      final active =
          await (db.select(db.workoutSessions)..where(
                (s) => s.status.equals('in_progress') & s.deletedAtMs.isNull(),
              ))
              .getSingleOrNull();
      if (active != null) return active.id;
      final now = _clock();
      final ms = now.millisecondsSinceEpoch;
      final id = _uuid.v4();
      await db
          .into(db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              id: id,
              title: validTitle,
              status: 'in_progress',
              startedAtMs: ms,
              startedOffsetMinutes: now.timeZoneOffset.inMinutes,
              createdAtMs: ms,
              updatedAtMs: ms,
              revision: 1,
              originDeviceId: await _deviceId(),
              performedOn: Value(dateKey(day ?? now)),
              focus: Value(validFocus),
              routineId: Value(routineId),
            ),
          );
      await _journal(id, 0);
      return id;
    });
  }

  Future<WorkoutSession> _requireSession(
    String id, {
    bool active = true,
  }) async {
    final session = await (db.select(
      db.workoutSessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (session == null) {
      throw const AppFailure('El entrenamiento no existe.');
    }
    if (session.deletedAtMs != null) {
      throw const AppFailure('El entrenamiento fue descartado.');
    }
    if (session.status == 'in_progress' &&
        await (db.select(db.wearReceipts)
                  ..where((r) => r.id.equals(id) & r.state.equals('applied')))
                .getSingleOrNull() !=
            null) {
      throw const AppFailure(
        'Esta sesión se registra en el reloj. Finalízala allí para editarla aquí.',
      );
    }
    if (active && session.status != 'in_progress') {
      throw const AppFailure('El entrenamiento ya está finalizado.');
    }
    return session;
  }

  Future<int> _bump(WorkoutSession session, {bool complete = false}) async {
    final now = max(session.updatedAtMs, _clock().millisecondsSinceEpoch);
    await (db.update(
      db.workoutSessions,
    )..where((s) => s.id.equals(session.id))).write(
      WorkoutSessionsCompanion(
        updatedAtMs: Value(now),
        revision: Value(session.revision + 1),
        status: complete ? const Value('completed') : const Value.absent(),
        completedAtMs: complete
            ? Value(max(session.startedAtMs, now))
            : const Value.absent(),
        elapsedMs: complete
            ? Value(
                session.elapsedMs +
                    (session.timerStartedAtMs == null
                        ? 0
                        : max(0, now - session.timerStartedAtMs!)),
              )
            : const Value.absent(),
        timerStartedAtMs: complete ? const Value(null) : const Value.absent(),
      ),
    );
    return session.revision;
  }

  Future<String> addExercise(
    String sessionId,
    String name, {
    String? exerciseId,
    String muscleGroup = 'General',
    int? targetSets,
    int? targetReps,
    int? defaultMilliLb,
  }) async {
    final validName = validateName(name, 'El ejercicio');
    if (!muscleGroups.contains(muscleGroup)) {
      throw const AppFailure('Grupo muscular inválido.');
    }
    final id = exerciseId ?? _uuid.v4();
    if ((targetSets != null && (targetSets < 1 || targetSets > 50)) ||
        (targetReps != null && (targetReps < 1 || targetReps > 1000)) ||
        (defaultMilliLb != null &&
            (defaultMilliLb < 0 || defaultMilliLb > 4400000))) {
      throw const AppFailure('Objetivos de ejercicio inválidos.');
    }
    _validateId(id);
    return db.transaction(() async {
      final session = await _requireSession(sessionId, active: false);
      final existing = await (db.select(
        db.sessionExercises,
      )..where((e) => e.id.equals(id))).getSingleOrNull();
      if (existing != null) {
        if (existing.sessionId != sessionId ||
            existing.name != validName ||
            existing.muscleGroup != muscleGroup) {
          throw const AppFailure('El UUID del ejercicio ya tiene otros datos.');
        }
        return id;
      }
      await _requireSession(sessionId);
      final rows = await (db.select(
        db.sessionExercises,
      )..where((e) => e.sessionId.equals(sessionId))).get();
      final position = rows.fold(-1, (p, e) => max(p, e.position)) + 1;
      final catalogId = await _catalogId(validName, muscleGroup);
      await db
          .into(db.sessionExercises)
          .insert(
            SessionExercisesCompanion.insert(
              id: id,
              sessionId: sessionId,
              name: validName,
              muscleGroup: Value(muscleGroup),
              catalogExerciseId: Value(catalogId),
              targetSets: Value(targetSets),
              targetReps: Value(targetReps),
              defaultMilliLb: Value(defaultMilliLb),
              position: position,
              createdAtMs: max(
                session.updatedAtMs,
                _clock().millisecondsSinceEpoch,
              ),
            ),
          );
      await _journal(sessionId, await _bump(session));
      return id;
    });
  }

  Future<String> addSet(
    String exerciseId, {
    required int repetitions,
    required int weightGrams,
    String? setId,
    int? weightMilliLb,
  }) async {
    if (repetitions < 1 ||
        repetitions > 1000 ||
        weightGrams < 0 ||
        weightGrams > 2000000) {
      throw const AppFailure('Repeticiones: 1–1000. Carga: 0–2000 kg.');
    }
    final id = setId ?? _uuid.v4();
    if (weightMilliLb != null &&
        (weightMilliLb < 0 ||
            weightMilliLb > 4400000 ||
            milliLbToGrams(weightMilliLb) != weightGrams)) {
      throw const AppFailure('Carga en lb inválida.');
    }
    _validateId(id);
    return db.transaction(() async {
      final exercise = await (db.select(
        db.sessionExercises,
      )..where((e) => e.id.equals(exerciseId))).getSingleOrNull();
      if (exercise == null) {
        throw const AppFailure('El ejercicio no existe.');
      }
      final existing = await (db.select(
        db.workoutSets,
      )..where((s) => s.id.equals(id))).getSingleOrNull();
      if (existing != null) {
        if (existing.exerciseId != exerciseId ||
            existing.repetitions != repetitions ||
            existing.weightGrams != weightGrams ||
            existing.weightMilliLb != weightMilliLb) {
          throw const AppFailure('El UUID de la serie ya tiene otros datos.');
        }
        return id;
      }
      final session = await _requireSession(exercise.sessionId);
      final sets = await (db.select(
        db.workoutSets,
      )..where((s) => s.exerciseId.equals(exerciseId))).get();
      await db
          .into(db.workoutSets)
          .insert(
            WorkoutSetsCompanion.insert(
              id: id,
              exerciseId: exerciseId,
              position: sets.fold(-1, (p, s) => max(p, s.position)) + 1,
              repetitions: repetitions,
              weightGrams: weightGrams,
              weightMilliLb: Value(weightMilliLb),
              recordedAtMs: max(
                session.updatedAtMs,
                _clock().millisecondsSinceEpoch,
              ),
            ),
          );
      await _journal(session.id, await _bump(session));
      return id;
    });
  }

  Future<void> removeSet(String setId) => db.transaction(() async {
    final set = await (db.select(
      db.workoutSets,
    )..where((s) => s.id.equals(setId))).getSingleOrNull();
    if (set == null) return;
    final exercise = await (db.select(
      db.sessionExercises,
    )..where((e) => e.id.equals(set.exerciseId))).getSingle();
    final session = await _requireSession(exercise.sessionId);
    await (db.delete(db.workoutSets)..where((s) => s.id.equals(setId))).go();
    await _journal(session.id, await _bump(session));
  });

  Future<void> finishWorkout(String id) => db.transaction(() async {
    final session = await _requireSession(id, active: false);
    if (session.status == 'completed') return;
    final workout = await _readWorkout(id);
    if (workout!.setCount == 0) {
      throw const AppFailure('Registra al menos una serie antes de finalizar.');
    }
    await _journal(id, await _bump(session, complete: true));
  });

  Future<void> checkpointForTransfer(String id) => db.transaction(() async {
    final session = await _requireSession(id);
    final at = max(session.updatedAtMs, _clock().millisecondsSinceEpoch);
    await (db.update(db.workoutSessions)..where((s) => s.id.equals(id))).write(
      WorkoutSessionsCompanion(
        elapsedMs: Value(
          session.elapsedMs +
              (session.timerStartedAtMs == null
                  ? 0
                  : max(0, at - session.timerStartedAtMs!)),
        ),
        timerStartedAtMs: Value(session.timerStartedAtMs == null ? null : at),
      ),
    );
    await _journal(id, await _bump(session));
  });

  void _validateId(String id) {
    if (!RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    ).hasMatch(id)) {
      throw const AppFailure('Se necesita un UUID v4 válido.');
    }
  }

  Future<void> _journal(String sessionId, int baseRevision) async {
    final workout = (await _readWorkout(sessionId))!;
    final payload = jsonEncode({
      'formatVersion': 2,
      'kind': 'local.session.snapshot',
      'baseLocalRevision': baseRevision,
      'localRevision': workout.revision,
      'session': workout.toJson(),
    });
    await db
        .into(db.pendingOperations)
        .insert(
          PendingOperationsCompanion.insert(
            id: _uuid.v4(),
            sessionId: sessionId,
            baseRevision: baseRevision,
            revision: workout.revision,
            createdAtMs: workout.updatedAtMs,
            payloadJson: payload,
            payloadSha256: sha256.convert(utf8.encode(payload)).toString(),
          ),
        );
  }

  Future<Workout?> getWorkout(String id) =>
      db.transaction(() => _readWorkout(id));

  Future<Workout?> _readWorkout(String id) async {
    final session = await (db.select(
      db.workoutSessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (session == null) return null;
    final rows =
        await (db.select(db.sessionExercises)
              ..where((e) => e.sessionId.equals(id))
              ..orderBy([(e) => OrderingTerm.asc(e.position)]))
            .get();
    final exercises = <RecordedExercise>[];
    for (final exercise in rows) {
      final sets =
          await (db.select(db.workoutSets)
                ..where((s) => s.exerciseId.equals(exercise.id))
                ..orderBy([(s) => OrderingTerm.asc(s.position)]))
              .get();
      exercises.add(
        RecordedExercise(
          id: exercise.id,
          name: exercise.name,
          position: exercise.position,
          createdAtMs: exercise.createdAtMs,
          muscleGroup: exercise.muscleGroup,
          catalogExerciseId: exercise.catalogExerciseId,
          targetSets: exercise.targetSets,
          targetReps: exercise.targetReps,
          defaultMilliLb: exercise.defaultMilliLb,
          sets: sets
              .map(
                (s) => RecordedSet(
                  id: s.id,
                  position: s.position,
                  repetitions: s.repetitions,
                  weightGrams: s.weightGrams,
                  recordedAtMs: s.recordedAtMs,
                  weightMilliLb: s.weightMilliLb,
                ),
              )
              .toList(),
        ),
      );
    }
    return Workout(
      id: session.id,
      title: session.title,
      status: session.status,
      startedAtMs: session.startedAtMs,
      startedOffsetMinutes: session.startedOffsetMinutes,
      completedAtMs: session.completedAtMs,
      createdAtMs: session.createdAtMs,
      updatedAtMs: session.updatedAtMs,
      revision: session.revision,
      originDeviceId: session.originDeviceId,
      performedOn: session.performedOn,
      focus: session.focus,
      elapsedMs: session.elapsedMs,
      timerStartedAtMs: session.timerStartedAtMs,
      deletedAtMs: session.deletedAtMs,
      routineId: session.routineId,
      exercises: exercises,
    );
  }

  Stream<Workout?> watchWorkout(String id) =>
      (db.select(db.workoutSessions)..where((s) => s.id.equals(id)))
          .watchSingleOrNull()
          .asyncMap((_) => getWorkout(id));

  Stream<String?> watchActiveId() =>
      (db.select(db.workoutSessions)..where(
            (s) => s.status.equals('in_progress') & s.deletedAtMs.isNull(),
          ))
          .watchSingleOrNull()
          .map((s) => s?.id);
  Future<String?> activeId() async =>
      (await (db.select(db.workoutSessions)..where(
                (s) => s.status.equals('in_progress') & s.deletedAtMs.isNull(),
              ))
              .getSingleOrNull())
          ?.id;

  Stream<List<WorkoutSummary>> watchHistory() => db
      .customSelect(
        '''
    SELECT s.id, s.title, s.started_at_ms, s.performed_on, s.focus, s.elapsed_ms,
      COUNT(DISTINCT e.id) AS exercise_count, COUNT(w.id) AS set_count,
      COALESCE(SUM(w.repetitions * w.weight_grams), 0) AS volume_grams
      , COALESCE(SUM(w.repetitions * COALESCE(w.weight_milli_lb, CAST(ROUND(w.weight_grams * 100000000.0 / 45359237) AS INTEGER))), 0) AS volume_milli_lb
    FROM workout_sessions s
    LEFT JOIN session_exercises e ON e.session_id = s.id
    LEFT JOIN workout_sets w ON w.exercise_id = e.id
    WHERE s.status = 'completed' AND s.deleted_at_ms IS NULL
    GROUP BY s.id
    ORDER BY s.performed_on DESC, s.started_at_ms DESC, s.id ASC
  ''',
        readsFrom: {db.workoutSessions, db.sessionExercises, db.workoutSets},
      )
      .watch()
      .map(
        (rows) => rows
            .map(
              (r) => WorkoutSummary(
                id: r.read<String>('id'),
                title: r.read<String>('title'),
                startedAtMs: r.read<int>('started_at_ms'),
                exerciseCount: r.read<int>('exercise_count'),
                setCount: r.read<int>('set_count'),
                volumeGrams: r.read<int>('volume_grams'),
                performedOn: r.read<String>('performed_on'),
                focus: r.read<String>('focus'),
                elapsedMs: r.read<int>('elapsed_ms'),
                volumeMilliLb: r.read<int>('volume_milli_lb'),
              ),
            )
            .toList(),
      );

  Future<String> _catalogId(String name, String group) async {
    final key = normalizedExercise(name);
    final existing =
        await (db.select(db.exerciseCatalog)..where(
              (e) => e.normalizedName.equals(key) & e.muscleGroup.equals(group),
            ))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    final id = _uuid.v4();
    await db
        .into(db.exerciseCatalog)
        .insert(
          ExerciseCatalogCompanion.insert(
            id: id,
            name: name,
            normalizedName: key,
            muscleGroup: group,
          ),
        );
    return id;
  }

  Future<RecordedSet?> lastSet(String exerciseId) async {
    final exercise = await (db.select(
      db.sessionExercises,
    )..where((e) => e.id.equals(exerciseId))).getSingle();
    final rows = await db
        .customSelect(
          '''
      SELECT w.* FROM workout_sets w JOIN session_exercises e ON e.id = w.exercise_id
      JOIN workout_sessions s ON s.id = e.session_id
      WHERE s.deleted_at_ms IS NULL AND (e.catalog_exercise_id = ? OR e.id = ?)
      ORDER BY w.recorded_at_ms DESC, w.position DESC, w.id DESC LIMIT 1
    ''',
          variables: [
            Variable<String>(exercise.catalogExerciseId ?? ''),
            Variable<String>(exercise.id),
          ],
        )
        .get();
    if (rows.isEmpty) return null;
    final r = rows.single;
    return RecordedSet(
      id: r.read<String>('id'),
      position: r.read<int>('position'),
      repetitions: r.read<int>('repetitions'),
      weightGrams: r.read<int>('weight_grams'),
      recordedAtMs: r.read<int>('recorded_at_ms'),
      weightMilliLb: r.readNullable<int>('weight_milli_lb'),
    );
  }

  Stream<List<ExerciseCatalogData>> watchCatalog() => (db.select(
    db.exerciseCatalog,
  )..orderBy([(e) => OrderingTerm.asc(e.name)])).watch();

  /// A tombstone preserves the UUID and the deletion in the local sync journal.
  Future<void> deleteWorkout(String id) => db.transaction(() async {
    final session = await (db.select(
      db.workoutSessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (session == null || session.deletedAtMs != null) return;
    final time = max(session.updatedAtMs, _clock().millisecondsSinceEpoch);
    await (db.update(db.workoutSessions)..where((s) => s.id.equals(id))).write(
      WorkoutSessionsCompanion(
        deletedAtMs: Value(time),
        timerStartedAtMs: const Value(null),
        elapsedMs: Value(
          session.elapsedMs +
              (session.timerStartedAtMs == null
                  ? 0
                  : max(0, time - session.timerStartedAtMs!)),
        ),
      ),
    );
    final windows =
        await (db.select(db.pulseWindows)..where(
              (w) =>
                  w.activityKind.equals('workout') &
                  w.activityId.equals(id) &
                  w.endAtMs.isNull(),
            ))
            .get();
    for (final window in windows) {
      await (db.update(
        db.pulseWindows,
      )..where((w) => w.id.equals(window.id))).write(
        PulseWindowsCompanion(endAtMs: Value(max(time, window.startAtMs))),
      );
    }
    await _journal(id, await _bump(session));
  });

  Future<void> discardWorkout(String id) => deleteWorkout(id);

  Future<void> toggleTimer(String id) => db.transaction(() async {
    final session = await _requireSession(id);
    final now = max(session.updatedAtMs, _clock().millisecondsSinceEpoch);
    final running = session.timerStartedAtMs != null;
    await (db.update(db.workoutSessions)..where((s) => s.id.equals(id))).write(
      WorkoutSessionsCompanion(
        elapsedMs: Value(
          session.elapsedMs +
              (running ? max(0, now - session.timerStartedAtMs!) : 0),
        ),
        timerStartedAtMs: running ? const Value(null) : Value(now),
      ),
    );
    await _journal(id, await _bump(session));
  });

  Future<void> editSet(String setId, int reps, int milliLb) => db.transaction(
    () async {
      if (reps < 1 || reps > 1000 || milliLb < 0 || milliLb > 4400000) {
        throw const AppFailure('Serie inválida.');
      }
      final s = await (db.select(
        db.workoutSets,
      )..where((s) => s.id.equals(setId))).getSingle();
      final e = await (db.select(
        db.sessionExercises,
      )..where((e) => e.id.equals(s.exerciseId))).getSingle();
      final session = await _requireSession(e.sessionId, active: false);
      await (db.update(db.workoutSets)..where((s) => s.id.equals(setId))).write(
        WorkoutSetsCompanion(
          repetitions: Value(reps),
          weightGrams: Value(milliLbToGrams(milliLb)),
          weightMilliLb: Value(milliLb),
        ),
      );
      await _journal(session.id, await _bump(session));
    },
  );
}
