import 'package:drift/drift.dart';

class WorkoutRoutines extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(length(trim(name)) BETWEEN 1 AND 100)',
    'CHECK(updated_at_ms >= created_at_ms)',
  ];
}

class RoutineExercises extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().references(WorkoutRoutines, #id)();
  TextColumn get name => text()();
  TextColumn get muscleGroup => text()();
  IntColumn get position => integer()();
  IntColumn get targetSets => integer()();
  IntColumn get targetReps => integer()();
  IntColumn get defaultMilliLb => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(length(trim(name)) BETWEEN 1 AND 100)',
    'CHECK(target_sets BETWEEN 1 AND 50)',
    'CHECK(target_reps BETWEEN 1 AND 1000)',
    'CHECK(default_milli_lb BETWEEN 0 AND 4400000)',
    'UNIQUE(routine_id, position)',
  ];
}
