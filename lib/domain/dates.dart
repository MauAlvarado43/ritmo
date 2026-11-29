import 'package:fitness_local_first/domain/failures.dart';

String formatLocalDate(int timestampMs) {
  final date = DateTime.fromMillisecondsSinceEpoch(
    timestampMs,
    isUtc: true,
  ).toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}/${two(date.month)}/${date.year} · ${two(date.hour)}:${two(date.minute)}';
}

String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
DateTime parseDay(String value) {
  final day = DateTime.tryParse(value);
  if (day == null || dateKey(day) != value) {
    throw const AppFailure('Fecha inválida.');
  }
  return DateTime(day.year, day.month, day.day);
}

const monthNames = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];
String dayLabel(String key) {
  final d = parseDay(key);
  return '${d.day} de ${monthNames[d.month - 1]}';
}

String durationLabel(int ms) {
  final seconds = ms ~/ 1000;
  return '${(seconds ~/ 3600).toString().padLeft(2, '0')}:${(seconds ~/ 60 % 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
}
