import 'dart:convert';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/health.dart';

/// Local formatting for imported records, independent of widgets and providers.
class HealthRecordDisplay {
  const HealthRecordDisplay({
    required this.title,
    required this.day,
    required this.detail,
    required this.details,
  });
  final String title, day, detail;
  final List<String> details;

  factory HealthRecordDisplay.fromRecord(HealthRecord record) {
    final data = (jsonDecode(record.payloadJson) as Map)['data'] as Map;
    final day = dateKey(
      DateTime.fromMillisecondsSinceEpoch(
        record.startAtMs,
        isUtc: true,
      ).add(Duration(minutes: record.offsetMinutes)),
    );
    final name = (data['title'] ?? data['name'])?.toString().trim();
    final title = name != null && name.isNotEmpty
        ? name
        : (record.kind == 'exercise' ? data['label'] : null)?.toString() ??
              healthKinds[record.kind]!;
    final detail = switch (record.kind) {
      'steps' => '${record.metricValue} pasos',
      'weight' => '${(record.metricValue! / 1000).toStringAsFixed(1)} kg',
      'heart' =>
        '${(record.metricValue! / record.sampleCount).toStringAsFixed(1)} bpm · ${record.sampleCount} muestras',
      'sleep' || 'exercise' => durationLabel(record.endAtMs - record.startAtMs),
      'nutrition' =>
        record.metricValue == null
            ? 'Energía no compartida'
            : '${(record.metricValue! / 1000).toStringAsFixed(0)} kcal',
      _ => '${(record.metricValue! / 1000000).toStringAsFixed(2)} km',
    };
    final details = ['Origen: Samsung Health', 'Fecha: $day', detail];
    if (data['notes'] is String &&
        (data['notes'] as String).trim().isNotEmpty) {
      details.add(data['notes'] as String);
    }
    if (record.kind == 'nutrition') {
      for (final entry in {
        'proteinMilliGrams': 'Proteína',
        'carbsMilliGrams': 'Carbohidratos',
        'fatMilliGrams': 'Grasa',
      }.entries) {
        final amount = data[entry.key] as int?;
        details.add(
          '${entry.value}: ${amount == null ? 'no compartida' : '${(amount / 1000).toStringAsFixed(1)} g'}',
        );
      }
    }
    if (record.kind == 'sleep') {
      details.add(
        'Etapas compartidas: ${(data['stages'] as List).length}. La duración mostrada es el intervalo de la sesión.',
      );
    }
    if (record.kind == 'exercise') {
      final segments = data['segments'] as List? ?? [];
      final reps = segments.fold<int>(
        0,
        (n, s) => n + ((s as Map)['reps'] as int? ?? 0),
      );
      if (reps > 0) details.add('Repeticiones compartidas: $reps');
    }
    return HealthRecordDisplay(
      title: title,
      day: day,
      detail: detail,
      details: List.unmodifiable(details),
    );
  }
}
