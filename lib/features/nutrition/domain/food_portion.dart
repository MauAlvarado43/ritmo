import 'dart:convert';

import 'package:fitness_local_first/domain/failures.dart';

/// Snapshot of values entered by the user, per serving (not a remote food database).
class FoodPortion {
  const FoodPortion({
    required this.foodId,
    required this.name,
    required this.serving,
    required this.kcalPerServing,
    this.quantityMilli = 1000,
    this.proteinMilliG,
    this.carbsMilliG,
    this.fatMilliG,
  });
  final String foodId, name, serving;
  final int kcalPerServing, quantityMilli;
  final int? proteinMilliG, carbsMilliG, fatMilliG;
  int scale(int value) => (value * quantityMilli + 500) ~/ 1000;
  int get kcal => scale(kcalPerServing);
  String get quantityLabel => (quantityMilli / 1000)
      .toStringAsFixed(quantityMilli % 1000 == 0 ? 0 : 1)
      .replaceAll('.', ',');
  FoodPortion withQuantity(int q) => FoodPortion(
    foodId: foodId,
    name: name,
    serving: serving,
    kcalPerServing: kcalPerServing,
    quantityMilli: q,
    proteinMilliG: proteinMilliG,
    carbsMilliG: carbsMilliG,
    fatMilliG: fatMilliG,
  );
  Map<String, Object?> toJson() => {
    'version': 1,
    'foodId': foodId,
    'name': name,
    'serving': serving,
    'kcalPerServing': kcalPerServing,
    'quantityMilli': quantityMilli,
    'proteinMilliG': proteinMilliG,
    'carbsMilliG': carbsMilliG,
    'fatMilliG': fatMilliG,
  };
  void validate() {
    if (name.trim().isEmpty ||
        name.length > 100 ||
        serving.trim().isEmpty ||
        serving.length > 100 ||
        kcalPerServing < 0 ||
        kcalPerServing > 20000 ||
        quantityMilli < 500 ||
        quantityMilli > 100000 ||
        quantityMilli % 500 != 0 ||
        [
          proteinMilliG,
          carbsMilliG,
          fatMilliG,
        ].any((v) => v != null && (v < 0 || v > 2000000))) {
      throw const AppFailure('Porción de alimento inválida.');
    }
  }

  static List<FoodPortion> decode(String json) =>
      (jsonDecode(json) as List).map((v) {
        final m = v as Map<String, dynamic>;
        if (m['version'] != 1) {
          throw const AppFailure('Versión de alimento no soportada.');
        }
        final p = FoodPortion(
          foodId: m['foodId'] as String,
          name: m['name'] as String,
          serving: m['serving'] as String,
          kcalPerServing: m['kcalPerServing'] as int,
          quantityMilli: m['quantityMilli'] as int,
          proteinMilliG: m['proteinMilliG'] as int?,
          carbsMilliG: m['carbsMilliG'] as int?,
          fatMilliG: m['fatMilliG'] as int?,
        );
        p.validate();
        return p;
      }).toList();
  static String encode(List<FoodPortion> portions) {
    if (portions.length > 100) {
      throw const AppFailure('Máximo 100 alimentos por comida.');
    }
    for (final p in portions) {
      p.validate();
    }
    return jsonEncode(portions.map((p) => p.toJson()).toList());
  }
}

int? parseMacro(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  if (!RegExp(r'^\d{1,4}(\.\d{1,3})?$').hasMatch(t)) {
    throw const AppFailure('Macros: 0–2000 g, hasta 3 decimales.');
  }
  final pieces = t.split('.');
  final n =
      int.parse(pieces.first) * 1000 +
      (pieces.length == 1 ? 0 : int.parse(pieces[1].padRight(3, '0')));
  if (n > 2000000) throw const AppFailure('Macros: 0–2000 g.');
  return n;
}

String macroLabel(int? value) => value == null
    ? ''
    : (value / 1000)
          .toStringAsFixed(3)
          .replaceFirst(RegExp(r'\.?0+$'), '')
          .replaceAll('.', ',');
String minuteLabel(int? minutes) => minutes == null
    ? 'Sin hora registrada'
    : '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
