import 'package:fitness_local_first/domain/failures.dart';

int parseCmMm(String input) {
  final value = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,3}(\.\d)?$').hasMatch(value)) {
    throw const AppFailure('Usa cm con hasta un decimal, por ejemplo 85,5.');
  }
  final parts = value.split('.');
  return int.parse(parts[0]) * 10 +
      (parts.length == 2 ? int.parse(parts[1]) : 0);
}

String cmLabel(int mm) =>
    mm % 10 == 0 ? '${mm ~/ 10}' : '${mm ~/ 10},${mm % 10}';
