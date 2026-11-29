import 'package:drift/drift.dart';

class WaterEntries extends Table {
  TextColumn get id => text()();
  TextColumn get performedOn => text()();
  IntColumn get minuteOfDay => integer()();
  IntColumn get amountMl => integer()();
  IntColumn get createdAtMs => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(minute_of_day BETWEEN 0 AND 1439)',
    'CHECK(amount_ml BETWEEN 1 AND 10000)',
  ];
}
