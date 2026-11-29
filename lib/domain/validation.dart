import 'package:fitness_local_first/domain/failures.dart';

String validateName(String input, String label) {
  final value = input.trim();
  if (value.isEmpty || value.length > 100) {
    throw AppFailure('$label debe tener entre 1 y 100 caracteres.');
  }
  return value;
}
