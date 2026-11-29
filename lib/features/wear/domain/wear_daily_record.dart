import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/nutrition.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/features/wear/domain/wear_snapshot.dart';

class WearDailyRecord {
  WearDailyRecord(this.payload, this.hash) {
    if (utf8.encode(payload).length > 16000 ||
        sha256.convert(utf8.encode(payload)).toString() != hash) {
      invalid();
    }
    final envelope = jsonDecode(payload) as Map<String, dynamic>;
    if (envelope['version'] != 1 || envelope['kind'] != 'daily') invalid();
    entry = Map<String, dynamic>.from(envelope['entry'] as Map);
    WearSnapshot.uuid(entry['id']);
    WearSnapshot.uuid(entry['originDeviceId']);
    if (!['water', 'body', 'meal'].contains(entry['type'])) invalid();
    if (dateKey(parseDay(entry['performedOn'] as String)) !=
        entry['performedOn']) {
      invalid();
    }
    WearSnapshot.integer(entry['recordedAtMs'], 1, 4102444800000);
    WearSnapshot.integer(entry['minuteOfDay'], 0, 1439);
    final data = Map<String, dynamic>.from(entry['data'] as Map);
    switch (type) {
      case 'water':
        WearSnapshot.integer(data['amountMl'], 1, 10000);
      case 'body':
        WearSnapshot.integer(data['weightGrams'], 1000, 500000);
        WearSnapshot.integer(data['waistMm'], 200, 3000);
      case 'meal':
        validateMeal(
          data['name'] as String,
          data['description'] as String,
          data['kcal'] as int,
          data['mealType'] as String,
        );
        if (data['menuId'] != null) WearSnapshot.uuid(data['menuId']);
        final portions = FoodPortion.decode(data['componentsJson'] as String);
        if (portions.isNotEmpty &&
            portions.fold(0, (n, p) => n + p.kcal) != data['kcal']) {
          invalid();
        }
    }
  }
  static Never invalid() =>
      throw const AppFailure('Registro diario del reloj inválido.');
  final String payload, hash;
  late final Map<String, dynamic> entry;
  String get id => entry['id'] as String;
  String get type => entry['type'] as String;
  String get day => entry['performedOn'] as String;
  int get minute => entry['minuteOfDay'] as int;
  int get time => entry['recordedAtMs'] as int;
  Map<String, dynamic> get data =>
      Map<String, dynamic>.from(entry['data'] as Map);
}
