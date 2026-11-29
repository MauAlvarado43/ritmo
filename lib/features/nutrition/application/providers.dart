import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/nutrition/data/nutrition_repository.dart';
import 'package:fitness_local_first/features/nutrition/data/food_repository.dart';

final nutritionRepositoryProvider = Provider(
  (ref) => NutritionRepository(ref.watch(databaseProvider)),
);
final mealsProvider = StreamProvider<List<MealEntry>>(
  (ref) => ref.watch(nutritionRepositoryProvider).watchMeals(),
);
final menusProvider = StreamProvider<List<MealMenu>>(
  (ref) => ref.watch(nutritionRepositoryProvider).watchMenus(),
);
final foodRepositoryProvider = Provider(
  (ref) => FoodRepository(ref.watch(databaseProvider)),
);
final foodsProvider = StreamProvider(
  (ref) => ref.watch(foodRepositoryProvider).watch(),
);
