import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/validation.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';

class FoodRepository {
  FoodRepository(this.db);
  final AppDatabase db;
  Stream<List<Food>> watch() =>
      (db.select(db.foods)..orderBy([(f) => OrderingTerm.asc(f.name)])).watch();
  Future<void> save(
    String name,
    String serving,
    int kcal, {
    String? id,
    int? protein,
    int? carbs,
    int? fat,
  }) async {
    validateName(name, 'El alimento');
    validateName(serving, 'La porción');
    final key = id ?? const Uuid().v4();
    FoodPortion(
      foodId: key,
      name: name,
      serving: serving,
      kcalPerServing: kcal,
      proteinMilliG: protein,
      carbsMilliG: carbs,
      fatMilliG: fat,
    ).validate();
    await db
        .into(db.foods)
        .insertOnConflictUpdate(
          FoodsCompanion.insert(
            id: key,
            name: name.trim(),
            serving: serving.trim(),
            kcal: kcal,
            proteinMilliG: Value(protein),
            carbsMilliG: Value(carbs),
            fatMilliG: Value(fat),
            updatedAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> remove(String id) async {
    await (db.delete(db.foods)..where((f) => f.id.equals(id))).go();
  }

  static FoodPortion portion(Food f) => FoodPortion(
    foodId: f.id,
    name: f.name,
    serving: f.serving,
    kcalPerServing: f.kcal,
    proteinMilliG: f.proteinMilliG,
    carbsMilliG: f.carbsMilliG,
    fatMilliG: f.fatMilliG,
  );
}
