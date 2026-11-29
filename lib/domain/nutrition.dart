import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/validation.dart';

const mealTypes = ['Desayuno', 'Comida', 'Cena', 'Snack'];

void validateMeal(String name, String description, int kcal, String type) {
  validateName(name, 'El nombre');
  if (description.length > 2000 ||
      kcal < 0 ||
      kcal > 20000 ||
      !mealTypes.contains(type)) {
    throw const AppFailure('Datos de comida inválidos.');
  }
}
