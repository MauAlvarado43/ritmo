import 'package:drift/drift.dart';

class HealthRecords extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get sourcePackage => text()();
  TextColumn get externalId => text()();
  IntColumn get startAtMs => integer()();
  IntColumn get endAtMs => integer()();
  IntColumn get offsetMinutes => integer()();
  IntColumn get sourceModifiedAtMs => integer()();
  TextColumn get payloadJson => text()();
  TextColumn get payloadSha256 => text()();
  IntColumn get importedAtMs => integer()();
  IntColumn get metricValue => integer().nullable()();
  IntColumn get sampleCount => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'UNIQUE(kind, source_package, external_id)',
    'CHECK(end_at_ms >= start_at_ms)',
    'CHECK(offset_minutes BETWEEN -840 AND 840)',
    'CHECK(length(payload_sha256) = 64)',
  ];
}

class HealthImportJobs extends Table {
  TextColumn get id => text()();
  TextColumn get state => text()();
  IntColumn get startedAtMs => integer()();
  IntColumn get finishedAtMs => integer().nullable()();
  TextColumn get requestJson => text()();
  TextColumn get summaryJson => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    "CHECK(state IN ('working', 'complete', 'interrupted'))",
  ];
}

class HealthHeartSamples extends Table {
  TextColumn get recordId =>
      text().references(HealthRecords, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  IntColumn get measuredAtMs => integer()();
  IntColumn get bpm => integer()();
  @override
  Set<Column> get primaryKey => {recordId, position};
  @override
  List<String> get customConstraints => [
    'CHECK(bpm BETWEEN 1 AND 400)',
    'CHECK(position >= 0)',
  ];
}

class HealthImportStaging extends Table {
  TextColumn get jobId => text().references(HealthImportJobs, #id)();
  TextColumn get recordId => text()();
  TextColumn get envelopeJson => text()();
  @override
  Set<Column> get primaryKey => {jobId, recordId};
}
