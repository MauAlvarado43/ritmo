import 'package:drift/drift.dart';

class LocalReminders extends Table {
  TextColumn get id => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  IntColumn get minuteOfDay => integer()();
  IntColumn get updatedAtMs => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    "CHECK(id IN ('food', 'water', 'workout', 'weight'))",
    'CHECK(minute_of_day BETWEEN 0 AND 1439)',
  ];
}
