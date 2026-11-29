part of 'app_database.dart';

/// Versioned schema transitions. Do not change without migration fixtures.
extension _DatabaseMigrations on AppDatabase {
  Future<void> _effortlessColumns(
    Migrator m, {
    required bool existingNutrition,
  }) async {
    await m.addColumn(workoutSessions, workoutSessions.routineId);
    await m.addColumn(sessionExercises, sessionExercises.targetSets);
    await m.addColumn(sessionExercises, sessionExercises.targetReps);
    await m.addColumn(sessionExercises, sessionExercises.defaultMilliLb);
    if (existingNutrition) {
      await m.addColumn(mealEntries, mealEntries.minuteOfDay);
      await m.addColumn(mealEntries, mealEntries.componentsJson);
      await m.addColumn(mealMenus, mealMenus.componentsJson);
    }
  }

  Future<void> _indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS water_day ON water_entries(performed_on, minute_of_day)',
    );
    await customStatement(
      "CREATE UNIQUE INDEX IF NOT EXISTS one_pulse_window ON pulse_windows((1)) WHERE end_at_ms IS NULL",
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS pulse_activity ON pulse_windows(activity_kind, activity_id, start_at_ms)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS measurement_day ON body_measurements(performed_on, created_at_ms)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS sleep_end ON sleep_entries(end_at_ms DESC)',
    );
    await customStatement(
      "CREATE UNIQUE INDEX IF NOT EXISTS one_active_session "
      "ON workout_sessions(status) WHERE status = 'in_progress' AND deleted_at_ms IS NULL",
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS history_started '
      'ON workout_sessions(status, started_at_ms DESC, id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS exercise_session '
      'ON session_exercises(session_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS sets_exercise '
      'ON workout_sets(exercise_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS workout_day ON workout_sessions(performed_on)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS run_day ON run_sessions(performed_on)',
    );
    await customStatement(
      "CREATE UNIQUE INDEX IF NOT EXISTS one_active_run ON run_sessions(source) WHERE status != 'completed'",
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS meal_day ON meal_entries(performed_on)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS pulse_time ON heart_samples(measured_at_ms DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS health_time ON health_records(kind, start_at_ms)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS health_heart_time ON health_heart_samples(measured_at_ms)',
    );
  }

  MigrationStrategy get _schemaMigration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _indexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 1 || from >= 9 || to != 9) {
        throw StateError('Migración no soportada: $from → $to');
      }
      await transaction(() async {
        if (from >= 5) {
          await m.addColumn(bodyMeasurements, bodyMeasurements.minuteOfDay);
        }
        if (from == 8) {
          await _indexes();
          return;
        }
        await m.createTable(wearReceipts);
        if (from == 7) return;
        await m.createTable(localReminders);
        if (from >= 3) {
          await m.addColumn(runSessions, runSessions.deletedAtMs);
        }
        if (from == 6) {
          await _indexes();
          return;
        }
        await m.createTable(workoutRoutines);
        await m.createTable(routineExercises);
        await m.createTable(foods);
        await m.createTable(waterEntries);
        await m.createTable(pulseWindows);
        if (from >= 3) {
          await _effortlessColumns(m, existingNutrition: true);
        }
        if (from == 5) {
          await _indexes();
          return;
        }
        await m.createTable(personalPreferences);
        await m.createTable(bodyMeasurements);
        await m.createTable(sleepEntries);
        if (from == 4) {
          await _indexes();
          return;
        }
        await m.createTable(healthRecords);
        await m.createTable(healthImportJobs);
        await m.createTable(healthImportStaging);
        await m.createTable(healthHeartSamples);
        if (from == 3) {
          await _indexes();
          return;
        }
        if (from == 1) await m.createTable(pendingOperations);
        await m.createTable(exerciseCatalog);
        await m.addColumn(workoutSessions, workoutSessions.performedOn);
        await m.addColumn(workoutSessions, workoutSessions.focus);
        await m.addColumn(workoutSessions, workoutSessions.elapsedMs);
        await m.addColumn(workoutSessions, workoutSessions.timerStartedAtMs);
        await m.addColumn(workoutSessions, workoutSessions.deletedAtMs);
        await customStatement('DROP INDEX IF EXISTS one_active_session');
        await m.addColumn(sessionExercises, sessionExercises.muscleGroup);
        await m.addColumn(sessionExercises, sessionExercises.catalogExerciseId);
        await m.addColumn(workoutSets, workoutSets.weightMilliLb);
        await m.createTable(runSessions);
        await m.createTable(runPoints);
        await m.createTable(mealMenus);
        await m.createTable(mealEntries);
        await m.createTable(heartSamples);
        await customStatement(
          "UPDATE workout_sessions SET performed_on = strftime('%Y-%m-%d', started_at_ms / 1000, 'unixepoch', printf('%+d minutes', started_offset_minutes))",
        );
        final oldExercises = await select(sessionExercises).get();
        for (final e in oldExercises) {
          final normalized = e.name.trim().toLowerCase().replaceAll(
            RegExp(r'\s+'),
            ' ',
          );
          var catalog =
              await (select(exerciseCatalog)..where(
                    (c) =>
                        c.normalizedName.equals(normalized) &
                        c.muscleGroup.equals('General'),
                  ))
                  .getSingleOrNull();
          if (catalog == null) {
            final id = const Uuid().v4();
            await into(exerciseCatalog).insert(
              ExerciseCatalogCompanion.insert(
                id: id,
                name: e.name,
                normalizedName: normalized,
                muscleGroup: 'General',
              ),
            );
            catalog = await (select(
              exerciseCatalog,
            )..where((c) => c.id.equals(id))).getSingle();
          }
          await (update(
            sessionExercises,
          )..where((row) => row.id.equals(e.id))).write(
            SessionExercisesCompanion(catalogExerciseId: Value(catalog.id)),
          );
        }
        await _effortlessColumns(m, existingNutrition: false);
        await _indexes();
        // Existing v1 sessions must not silently miss the future sync journal.
        final sessions = from == 1
            ? await select(workoutSessions).get()
            : <WorkoutSession>[];
        for (final session in sessions) {
          final exercises =
              await (select(sessionExercises)
                    ..where((e) => e.sessionId.equals(session.id))
                    ..orderBy([(e) => OrderingTerm.asc(e.position)]))
                  .get();
          final payload = <String, Object?>{
            'formatVersion': 1,
            'kind': 'local.session.snapshot',
            'baseLocalRevision': 0,
            'localRevision': session.revision,
            'session': {
              'id': session.id,
              'title': session.title,
              'status': session.status,
              'startedAtMs': session.startedAtMs,
              'startedOffsetMinutes': session.startedOffsetMinutes,
              'completedAtMs': session.completedAtMs,
              'createdAtMs': session.createdAtMs,
              'updatedAtMs': session.updatedAtMs,
              'revision': session.revision,
              'originDeviceId': session.originDeviceId,
              'exercises': [
                for (final e in exercises)
                  {
                    'id': e.id,
                    'name': e.name,
                    'position': e.position,
                    'createdAtMs': e.createdAtMs,
                    'sets': [
                      for (final s
                          in await (select(workoutSets)
                                ..where((s) => s.exerciseId.equals(e.id))
                                ..orderBy([
                                  (s) => OrderingTerm.asc(s.position),
                                ]))
                              .get())
                        {
                          'id': s.id,
                          'position': s.position,
                          'repetitions': s.repetitions,
                          'weightGrams': s.weightGrams,
                          'recordedAtMs': s.recordedAtMs,
                        },
                    ],
                  },
              ],
            },
          };
          final json = jsonEncode(payload);
          await into(pendingOperations).insert(
            PendingOperationsCompanion.insert(
              id: const Uuid().v4(),
              sessionId: session.id,
              baseRevision: 0,
              revision: session.revision,
              createdAtMs: session.updatedAtMs,
              payloadJson: json,
              payloadSha256: sha256.convert(utf8.encode(json)).toString(),
            ),
          );
        }
      });
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
