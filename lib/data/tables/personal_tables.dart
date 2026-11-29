import 'package:drift/drift.dart';

@DataClassName('PersonalPreferencesRecord')
class PersonalPreferences extends Table {
  TextColumn get id => text()();
  IntColumn get singleton => integer().withDefault(const Constant(1))();
  TextColumn get name => text()();
  TextColumn get goal => text()();
  IntColumn get heightMm => integer().nullable()();
  IntColumn get weeklyWorkouts => integer().nullable()();
  IntColumn get dailyKcal => integer().nullable()();
  IntColumn get sleepTargetMinutes => integer().nullable()();
  TextColumn get defaultFocus => text()();
  IntColumn get statsDays => integer()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'UNIQUE(singleton)',
    'CHECK(singleton = 1)',
    'CHECK(length(name) <= 100 AND length(goal) <= 500)',
    'CHECK(height_mm IS NULL OR height_mm BETWEEN 500 AND 3000)',
    'CHECK(weekly_workouts IS NULL OR weekly_workouts BETWEEN 1 AND 14)',
    'CHECK(daily_kcal IS NULL OR daily_kcal BETWEEN 1 AND 20000)',
    'CHECK(sleep_target_minutes IS NULL OR sleep_target_minutes BETWEEN 60 AND 1440)',
    'CHECK(stats_days IN (7,30,90))',
    'CHECK(updated_at_ms >= created_at_ms)',
  ];
}

@DataClassName('BodyMeasurementRecord')
class BodyMeasurements extends Table {
  TextColumn get id => text()();
  TextColumn get performedOn => text()();
  IntColumn get minuteOfDay => integer().nullable()();
  IntColumn get weightGrams => integer().nullable()();
  IntColumn get waistMm => integer().nullable()();
  TextColumn get notes => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(weight_grams IS NOT NULL OR waist_mm IS NOT NULL)',
    'CHECK(weight_grams IS NULL OR weight_grams BETWEEN 1000 AND 500000)',
    'CHECK(waist_mm IS NULL OR waist_mm BETWEEN 200 AND 3000)',
    'CHECK(length(notes) <= 1000)',
    'CHECK(updated_at_ms >= created_at_ms)',
  ];
}

class SleepEntries extends Table {
  TextColumn get id => text()();
  IntColumn get startAtMs => integer()();
  IntColumn get endAtMs => integer()();
  IntColumn get startOffsetMinutes => integer()();
  IntColumn get endOffsetMinutes => integer()();
  IntColumn get quality => integer().nullable()();
  TextColumn get notes => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'UNIQUE(start_at_ms, end_at_ms)',
    'CHECK(end_at_ms > start_at_ms AND end_at_ms - start_at_ms <= 129600000)',
    'CHECK(start_offset_minutes BETWEEN -840 AND 840)',
    'CHECK(end_offset_minutes BETWEEN -840 AND 840)',
    'CHECK(quality IS NULL OR quality BETWEEN 1 AND 5)',
    'CHECK(length(notes) <= 1000)',
    'CHECK(updated_at_ms >= created_at_ms)',
  ];
}
