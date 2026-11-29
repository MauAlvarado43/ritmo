import 'package:drift/drift.dart';

@DataClassName('MealMenu')
class MealMenus extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  IntColumn get kcal => integer()();
  TextColumn get mealType => text()();
  IntColumn get updatedAtMs => integer()();
  TextColumn get componentsJson => text().withDefault(const Constant('[]'))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => ['CHECK(kcal BETWEEN 0 AND 20000)'];
}

class MealEntries extends Table {
  TextColumn get id => text()();
  TextColumn get performedOn => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  IntColumn get kcal => integer()();
  TextColumn get mealType => text()();
  TextColumn get status => text()();
  TextColumn get menuId => text().nullable()();
  IntColumn get createdAtMs => integer()();
  IntColumn get minuteOfDay => integer().nullable()();
  TextColumn get componentsJson => text().withDefault(const Constant('[]'))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(kcal BETWEEN 0 AND 20000)',
    "CHECK(status IN ('planned','eaten'))",
    'CHECK(minute_of_day IS NULL OR minute_of_day BETWEEN 0 AND 1439)',
  ];
}

class Foods extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get serving => text()();
  IntColumn get kcal => integer()();
  IntColumn get proteinMilliG => integer().nullable()();
  IntColumn get carbsMilliG => integer().nullable()();
  IntColumn get fatMilliG => integer().nullable()();
  IntColumn get updatedAtMs => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK(length(trim(name)) BETWEEN 1 AND 100)',
    'CHECK(length(trim(serving)) BETWEEN 1 AND 100)',
    'CHECK(kcal BETWEEN 0 AND 20000)',
    'CHECK(protein_milli_g IS NULL OR protein_milli_g BETWEEN 0 AND 2000000)',
    'CHECK(carbs_milli_g IS NULL OR carbs_milli_g BETWEEN 0 AND 2000000)',
    'CHECK(fat_milli_g IS NULL OR fat_milli_g BETWEEN 0 AND 2000000)',
  ];
}
