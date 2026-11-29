import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/record_origin.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';

class SleepRepository {
  SleepRepository(this.db, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() clock;
  Selectable<QueryRow> _query() => db.customSelect(
    '''
    SELECT id, start_at_ms, end_at_ms, start_offset_minutes AS start_offset,
      end_offset_minutes AS end_offset, quality, notes, 'manual' AS origin, NULL AS payload
    FROM sleep_entries
    UNION ALL SELECT id, start_at_ms, end_at_ms, offset_minutes, offset_minutes,
      NULL, '', 'samsung', payload_json FROM health_records WHERE kind = 'sleep'
    ORDER BY end_at_ms DESC, id DESC''',
    readsFrom: {db.sleepEntries, db.healthRecords},
  );
  Stream<List<SleepSession>> watch() =>
      _query().watch().map((rows) => [for (final r in rows) _map(r)]);
  Future<List<SleepSession>> load() =>
      _query().get().then((rows) => [for (final r in rows) _map(r)]);
  SleepSession _map(QueryRow r) {
    final payload = r.readNullable<String>('payload');
    final data = payload == null
        ? null
        : (jsonDecode(payload) as Map)['data'] as Map;
    return SleepSession(
      id: r.read('id'),
      startMs: r.read('start_at_ms'),
      endMs: r.read('end_at_ms'),
      startOffset: r.read('start_offset'),
      endOffset: r.read('end_offset'),
      origin: r.read<String>('origin') == 'manual'
          ? RecordOrigin.manual
          : RecordOrigin.samsung,
      quality: r.readNullable('quality'),
      notes: data?['notes'] as String? ?? r.read('notes'),
      stageCount: (data?['stages'] as List?)?.length,
      stages: List.unmodifiable([
        for (final raw in data?['stages'] as List? ?? [])
          if (raw is Map &&
              raw['startMs'] is int &&
              raw['endMs'] is int &&
              raw['stage'] is int)
            SleepStage(
              raw['startMs'] as int,
              raw['endMs'] as int,
              SleepPhase.fromHealthConnect(raw['stage'] as int),
            ),
      ]),
    );
  }

  Future<String> save(
    DateTime start,
    DateTime end, {
    int? quality,
    String notes = '',
    String? id,
  }) async {
    final a = start.millisecondsSinceEpoch, b = end.millisecondsSinceEpoch;
    if (b <= a ||
        b - a > const Duration(hours: 36).inMilliseconds ||
        b > clock().millisecondsSinceEpoch + 60000 ||
        (quality != null && (quality < 1 || quality > 5)) ||
        notes.trim().length > 1000) {
      throw const AppFailure(
        'Revisa las horas: el despertar debe ser posterior, estar en el pasado y el intervalo no superar 36 h.',
      );
    }
    return db.transaction(() async {
      final prior = id == null
          ? null
          : await (db.select(
              db.sleepEntries,
            )..where((s) => s.id.equals(id))).getSingleOrNull();
      if (id != null && prior == null) {
        throw const AppFailure(
          'El registro ya no existe o pertenece a Samsung Health.',
        );
      }
      final duplicate =
          await (db.select(db.sleepEntries)
                ..where((s) => s.startAtMs.equals(a) & s.endAtMs.equals(b)))
              .getSingleOrNull();
      if (duplicate != null && duplicate.id != id) {
        throw const AppFailure('Ese intervalo de sueño ya está registrado.');
      }
      final time = max(prior?.updatedAtMs ?? 0, clock().millisecondsSinceEpoch);
      final recordId = prior?.id ?? const Uuid().v4();
      await db
          .into(db.sleepEntries)
          .insertOnConflictUpdate(
            SleepEntriesCompanion.insert(
              id: recordId,
              startAtMs: a,
              endAtMs: b,
              startOffsetMinutes: prior?.startAtMs == a
                  ? prior!.startOffsetMinutes
                  : start.timeZoneOffset.inMinutes,
              endOffsetMinutes: prior?.endAtMs == b
                  ? prior!.endOffsetMinutes
                  : end.timeZoneOffset.inMinutes,
              quality: Value(quality),
              notes: notes.trim(),
              createdAtMs: prior?.createdAtMs ?? time,
              updatedAtMs: time,
            ),
          );
      return recordId;
    });
  }

  Future<void> remove(String id) =>
      (db.delete(db.sleepEntries)..where((s) => s.id.equals(id))).go();
}
