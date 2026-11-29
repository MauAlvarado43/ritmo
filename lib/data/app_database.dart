import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/data/tables/health_tables.dart';
import 'package:fitness_local_first/data/tables/nutrition_tables.dart';
import 'package:fitness_local_first/data/tables/personal_tables.dart';
import 'package:fitness_local_first/data/tables/pulse_tables.dart';
import 'package:fitness_local_first/data/tables/running_tables.dart';
import 'package:fitness_local_first/data/tables/workout_tables.dart';
import 'package:fitness_local_first/data/tables/routine_tables.dart';
import 'package:fitness_local_first/data/tables/hydration_tables.dart';
import 'package:fitness_local_first/data/tables/reminder_tables.dart';
import 'package:fitness_local_first/data/tables/wear_tables.dart';
import 'package:fitness_local_first/platform/private_storage.dart';

part 'app_database.g.dart';
part 'database_migrations.dart';

@DriftDatabase(
  tables: [
    WorkoutSessions,
    SessionExercises,
    WorkoutSets,
    LocalMetadata,
    PendingOperations,
    ExerciseCatalog,
    RunSessions,
    RunPoints,
    MealMenus,
    MealEntries,
    HeartSamples,
    HealthRecords,
    HealthImportJobs,
    HealthImportStaging,
    HealthHeartSamples,
    PersonalPreferences,
    BodyMeasurements,
    SleepEntries,
    WorkoutRoutines,
    RoutineExercises,
    Foods,
    WaterEntries,
    PulseWindows,
    LocalReminders,
    WearReceipts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'fitness',
              native: DriftNativeOptions(
                databaseDirectory: getPrivateDatabaseDirectory,
              ),
            ),
      );

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => _schemaMigration;
}
