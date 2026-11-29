import 'package:drift/drift.dart';

class WorkoutSessions extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get status => text()();
  IntColumn get startedAtMs => integer()();
  IntColumn get startedOffsetMinutes => integer()();
  IntColumn get completedAtMs => integer().nullable()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
  IntColumn get revision => integer()();
  TextColumn get originDeviceId => text()();
  TextColumn get performedOn => text().withDefault(const Constant(''))();
  TextColumn get focus => text().withDefault(const Constant('General'))();
  IntColumn get elapsedMs => integer().withDefault(const Constant(0))();
  IntColumn get timerStartedAtMs => integer().nullable()();
  IntColumn get deletedAtMs => integer().nullable()();
  TextColumn get routineId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(length(trim(title)) BETWEEN 1 AND 100)',
    "CHECK(status IN ('in_progress', 'completed'))",
    "CHECK((status = 'in_progress' AND completed_at_ms IS NULL) OR "
        "(status = 'completed' AND completed_at_ms IS NOT NULL AND completed_at_ms >= started_at_ms))",
    'CHECK(revision > 0)',
    'CHECK(updated_at_ms >= created_at_ms)',
    'CHECK(started_offset_minutes BETWEEN -840 AND 840)',
  ];
}

class SessionExercises extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(WorkoutSessions, #id)();
  TextColumn get name => text()();
  IntColumn get position => integer()();
  IntColumn get createdAtMs => integer()();
  TextColumn get muscleGroup => text().withDefault(const Constant('General'))();
  TextColumn get catalogExerciseId =>
      text().nullable().references(ExerciseCatalog, #id)();
  IntColumn get targetSets => integer().nullable()();
  IntColumn get targetReps => integer().nullable()();
  IntColumn get defaultMilliLb => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(length(trim(name)) BETWEEN 1 AND 100)',
    'CHECK(position >= 0)',
    'UNIQUE(session_id, position)',
  ];
}

class WorkoutSets extends Table {
  TextColumn get id => text()();
  TextColumn get exerciseId => text().references(SessionExercises, #id)();
  IntColumn get position => integer()();
  IntColumn get repetitions => integer()();
  IntColumn get weightGrams => integer()();
  IntColumn get recordedAtMs => integer()();
  IntColumn get weightMilliLb => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(position >= 0)',
    'CHECK(repetitions BETWEEN 1 AND 1000)',
    'CHECK(weight_grams BETWEEN 0 AND 2000000)',
    'UNIQUE(exercise_id, position)',
  ];
}

class LocalMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

class PendingOperations extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(WorkoutSessions, #id)();
  IntColumn get baseRevision => integer()();
  IntColumn get revision => integer()();
  IntColumn get createdAtMs => integer()();
  TextColumn get payloadJson => text()();
  TextColumn get payloadSha256 => text()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(base_revision >= 0 AND revision > base_revision)',
    'CHECK(length(payload_sha256) = 64)',
    'UNIQUE(session_id, revision)',
  ];
}

class ExerciseCatalog extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text()();
  TextColumn get muscleGroup => text()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'UNIQUE(normalized_name, muscle_group)',
  ];
}
