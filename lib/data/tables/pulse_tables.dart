import 'package:drift/drift.dart';

class HeartSamples extends Table {
  TextColumn get id => text()();
  TextColumn get deviceId => text()();
  IntColumn get bpmMilli => integer()();
  IntColumn get measuredAtMs => integer()();
  BoolColumn get simulated => boolean()();
  TextColumn get payloadSha256 => text()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(bpm_milli BETWEEN 10000 AND 400000)',
  ];
}

class PulseWindows extends Table {
  TextColumn get id => text()();
  TextColumn get activityId => text()();
  TextColumn get activityKind => text()();
  IntColumn get startAtMs => integer()();
  IntColumn get endAtMs => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    "CHECK(activity_kind IN ('workout', 'run'))",
    'CHECK(end_at_ms IS NULL OR end_at_ms >= start_at_ms)',
  ];
}
