import 'package:fitness_local_first/domain/record_origin.dart';

class BodySample {
  const BodySample({
    required this.id,
    required this.day,
    required this.origin,
    this.weightGrams,
    this.waistMm,
    this.notes = '',
    this.recordedAtMs = 0,
    this.minuteOfDay,
  });
  final String id, day, notes;
  final int? weightGrams, waistMm;
  final int recordedAtMs;
  final int? minuteOfDay;
  final RecordOrigin origin;
}
