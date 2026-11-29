import 'dart:math';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/record_origin.dart';
import 'package:fitness_local_first/features/body/domain/body_sample.dart';

class BodyRepository {
  BodyRepository(this.db, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() clock;
  Stream<List<BodySample>> watch() => db
      .customSelect(
        '''SELECT id, performed_on AS day,
    weight_grams, waist_mm, notes, created_at_ms AS time, 'manual' AS origin, NULL AS payload, 0 AS offset, minute_of_day
    FROM body_measurements UNION ALL SELECT id, '', metric_value, NULL, '', start_at_ms,
    'samsung', payload_json, offset_minutes, NULL FROM health_records WHERE kind = 'weight'
    ORDER BY time DESC, id DESC''',
        readsFrom: {db.bodyMeasurements, db.healthRecords},
      )
      .watch()
      .map((rows) {
        final samples = [
          for (final r in rows)
            BodySample(
              id: r.read('id'),
              day: r.read<String>('origin') == 'manual'
                  ? r.read('day')
                  : dateKey(
                      DateTime.fromMillisecondsSinceEpoch(
                        r.read('time'),
                        isUtc: true,
                      ).add(Duration(minutes: r.read('offset'))),
                    ),
              origin: r.read<String>('origin') == 'manual'
                  ? RecordOrigin.manual
                  : RecordOrigin.samsung,
              weightGrams: r.readNullable('weight_grams'),
              waistMm: r.readNullable('waist_mm'),
              recordedAtMs: r.read('time'),
              minuteOfDay: r.readNullable<int>('minute_of_day'),
              notes: r.readNullable<String>('payload') == null
                  ? r.read('notes')
                  : ((jsonDecode(r.read<String>('payload')) as Map)['data']
                                as Map)['notes']
                            as String? ??
                        '',
            ),
        ];
        samples.sort((a, b) {
          final day = b.day.compareTo(a.day);
          if (day != 0) return day;
          final time = b.recordedAtMs.compareTo(a.recordedAtMs);
          return time != 0 ? time : b.id.compareTo(a.id);
        });
        return samples;
      });
  Future<String> save(
    String day, {
    int? weightGrams,
    int? waistMm,
    String notes = '',
    String? id,
    int? minuteOfDay,
  }) async {
    final date = parseDay(day), now = clock();
    if (date.isAfter(DateTime(now.year, now.month, now.day))) {
      throw const AppFailure(
        'La fecha de una medición no puede estar en el futuro.',
      );
    }
    if ((minuteOfDay != null && (minuteOfDay < 0 || minuteOfDay > 1439)) ||
        (weightGrams == null && waistMm == null) ||
        (weightGrams != null && (weightGrams < 1000 || weightGrams > 500000)) ||
        (waistMm != null && (waistMm < 200 || waistMm > 3000)) ||
        notes.trim().length > 1000) {
      throw const AppFailure(
        'Registra peso (1–500 kg) o cintura (20–300 cm) y revisa los valores.',
      );
    }
    return db.transaction(() async {
      final prior = id == null
          ? null
          : await (db.select(
              db.bodyMeasurements,
            )..where((m) => m.id.equals(id))).getSingleOrNull();
      if (id != null && prior == null) {
        throw const AppFailure('La medición ya no existe.');
      }
      final time = max(prior?.updatedAtMs ?? 0, clock().millisecondsSinceEpoch);
      final recordId = prior?.id ?? const Uuid().v4();
      await db
          .into(db.bodyMeasurements)
          .insertOnConflictUpdate(
            BodyMeasurementsCompanion.insert(
              id: recordId,
              performedOn: day,
              minuteOfDay: Value(minuteOfDay ?? prior?.minuteOfDay),
              weightGrams: Value(weightGrams),
              waistMm: Value(waistMm),
              notes: notes.trim(),
              createdAtMs: prior?.createdAtMs ?? time,
              updatedAtMs: time,
            ),
          );
      return recordId;
    });
  }

  Future<void> remove(String id) =>
      (db.delete(db.bodyMeasurements)..where((m) => m.id.equals(id))).go();
}
