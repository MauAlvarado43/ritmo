import 'package:fitness_local_first/domain/failures.dart';

/// Parses kg without floating point rounding. Accepts Spanish decimal commas.
int parseWeightGrams(String input) {
  final value = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,4}(\.\d{1,3})?$').hasMatch(value)) {
    throw const AppFailure('Usa kg con hasta 3 decimales (ej. 22,5).');
  }
  final parts = value.split('.');
  final grams =
      int.parse(parts[0]) * 1000 +
      (parts.length == 2 ? int.parse(parts[1].padRight(3, '0')) : 0);
  if (grams > 2000000) {
    throw const AppFailure('La carga debe estar entre 0 y 2000 kg.');
  }
  return grams;
}

String formatKg(int grams) {
  final whole = grams ~/ 1000;
  final remainder = grams % 1000;
  if (remainder == 0) return '$whole';
  final fraction = remainder
      .toString()
      .padLeft(3, '0')
      .replaceAll(RegExp(r'0+$'), '');
  return '$whole,$fraction';
}

int parseMilliLb(String input) {
  final value = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,4}(\.\d{1,3})?$').hasMatch(value)) {
    throw const AppFailure('Usa lb con hasta 3 decimales.');
  }
  final p = value.split('.');
  final result =
      int.parse(p[0]) * 1000 +
      (p.length == 2 ? int.parse(p[1].padRight(3, '0')) : 0);
  if (result > 4400000) {
    throw const AppFailure('La carga debe estar entre 0 y 4400 lb.');
  }
  return result;
}

int milliLbToGrams(int value) => (value * 45359237 + 50000000) ~/ 100000000;
int gramsToMilliLb(int value) => (value * 100000000 + 22679618) ~/ 45359237;
String formatLb(int value) => formatKg(value); // both values have scale 1000

String kgEquivalent(String input) {
  try {
    return '≈ ${formatKg(milliLbToGrams(parseMilliLb(input)))} kg';
  } on AppFailure {
    return 'Equivalencia en kg';
  }
}
