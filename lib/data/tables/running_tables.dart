import 'package:drift/drift.dart';

class RunSessions extends Table {
  TextColumn get id => text()();
  TextColumn get performedOn => text()();
  TextColumn get source => text()();
  TextColumn get status => text()();
  IntColumn get elapsedMs => integer()();
  IntColumn get timerStartedAtMs => integer().nullable()();
  IntColumn get distanceMm => integer()();
  IntColumn get createdAtMs => integer()();
  IntColumn get checkpointAtMs => integer()();
  IntColumn get deletedAtMs => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    "CHECK(source IN ('manual','gps'))",
    "CHECK(status IN ('running','paused','completed'))",
    'CHECK(elapsed_ms >= 0 AND distance_mm >= 0)',
    "CHECK((status = 'running' AND timer_started_at_ms IS NOT NULL) OR (status != 'running' AND timer_started_at_ms IS NULL))",
  ];
}

class RunPoints extends Table {
  TextColumn get id => text()();
  TextColumn get runId => text().references(RunSessions, #id)();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get accuracy => real()();
  IntColumn get measuredAtMs => integer()();
  IntColumn get deltaMm => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(latitude BETWEEN -90 AND 90)',
    'CHECK(longitude BETWEEN -180 AND 180)',
    'CHECK(accuracy >= 0 AND delta_mm >= 0)',
  ];
}
