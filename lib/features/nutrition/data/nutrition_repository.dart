import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/nutrition.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';

class NutritionRepository {
  NutritionRepository(this.db, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() now;
  static const uuid = Uuid();
  int get ms => now().millisecondsSinceEpoch;
  Stream<List<MealEntry>> watchMeals() =>
      (db.select(db.mealEntries)..orderBy([
            (m) => OrderingTerm.desc(m.performedOn),
            (m) => OrderingTerm.asc(m.minuteOfDay),
            (m) => OrderingTerm.asc(m.createdAtMs),
          ]))
          .watch();
  Stream<List<MealMenu>> watchMenus() => (db.select(
    db.mealMenus,
  )..orderBy([(m) => OrderingTerm.asc(m.name)])).watch();
  Future<void> saveMenu(
    String name,
    String description,
    int kcal,
    String type, {
    String? id,
    List<FoodPortion>? components,
  }) async {
    validateMeal(name, description, kcal, type);
    final key = id ?? uuid.v4();
    final old = id == null
        ? null
        : await (db.select(
            db.mealMenus,
          )..where((m) => m.id.equals(id))).getSingleOrNull();
    final json = components == null
        ? old?.componentsJson ?? '[]'
        : FoodPortion.encode(components);
    if (components != null &&
        components.isNotEmpty &&
        components.fold(0, (n, p) => n + p.kcal) != kcal) {
      throw const AppFailure('Las kcal no coinciden con los alimentos.');
    }
    await db
        .into(db.mealMenus)
        .insertOnConflictUpdate(
          MealMenusCompanion.insert(
            id: key,
            name: name.trim(),
            description: description.trim(),
            kcal: kcal,
            mealType: type,
            updatedAtMs: ms,
            componentsJson: Value(json),
          ),
        );
  }

  Future<void> saveMeal(
    String day,
    String name,
    String description,
    int kcal,
    String type, {
    bool eaten = true,
    String? menuId,
    String? id,
    int? minuteOfDay,
    List<FoodPortion>? components,
  }) async {
    parseDay(day);
    validateMeal(name, description, kcal, type);
    if (minuteOfDay != null && (minuteOfDay < 0 || minuteOfDay > 1439)) {
      throw const AppFailure('Hora de comida inválida.');
    }
    final old = id == null
        ? null
        : await (db.select(
            db.mealEntries,
          )..where((m) => m.id.equals(id))).getSingleOrNull();
    final json = components == null
        ? old?.componentsJson ?? '[]'
        : FoodPortion.encode(components);
    if (components != null &&
        components.isNotEmpty &&
        components.fold(0, (n, p) => n + p.kcal) != kcal) {
      throw const AppFailure('Las kcal no coinciden con los alimentos.');
    }
    await db
        .into(db.mealEntries)
        .insertOnConflictUpdate(
          MealEntriesCompanion.insert(
            id: id ?? uuid.v4(),
            performedOn: day,
            name: name.trim(),
            description: description.trim(),
            kcal: kcal,
            mealType: type,
            status: eaten ? 'eaten' : 'planned',
            menuId: Value(menuId ?? old?.menuId),
            createdAtMs: old?.createdAtMs ?? ms,
            minuteOfDay: Value(minuteOfDay ?? old?.minuteOfDay),
            componentsJson: Value(json),
          ),
        );
  }

  Future<void> markEaten(String id) async =>
      (db.update(db.mealEntries)..where((m) => m.id.equals(id))).write(
        const MealEntriesCompanion(status: Value('eaten')),
      );
  Future<void> removeMeal(String id) async =>
      (db.delete(db.mealEntries)..where((m) => m.id.equals(id))).go();
  Future<void> removeMenu(String id) async =>
      (db.delete(db.mealMenus)..where((m) => m.id.equals(id))).go();
}
