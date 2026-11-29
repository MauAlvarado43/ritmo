import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/features/pulse/data/pulse_queries.dart';

class PulseRepository {
  PulseRepository(this.db, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() now;
  static const uuid = Uuid();
  int get ms => now().millisecondsSinceEpoch;
  Future<void> setActivity(
    String? kind,
    String? id, {
    int? startedAtMs,
    int? boundaryAtMs,
  }) => db.transaction(() async {
    if ((id == null) != (kind == null) ||
        (kind != null && kind != 'workout' && kind != 'run')) {
      throw const AppFailure('Actividad de pulso inválida.');
    }
    // A queued provider event must not reopen a deleted activity's window.
    if (id != null) {
      final deleted = await db
          .customSelect(
            kind == 'workout'
                ? 'SELECT deleted_at_ms FROM workout_sessions WHERE id = ?'
                : 'SELECT deleted_at_ms FROM run_sessions WHERE id = ?',
            variables: [Variable(id)],
          )
          .getSingleOrNull();
      if (deleted?.readNullable<int>('deleted_at_ms') != null) return;
    }
    final open = await (db.select(
      db.pulseWindows,
    )..where((w) => w.endAtMs.isNull())).getSingleOrNull();
    if (open?.activityId == id && open?.activityKind == kind) return;
    final at = max(boundaryAtMs ?? ms, open?.startAtMs ?? 0);
    if (open != null) {
      var end = at;
      if (open.activityKind == 'run') {
        final run = await (db.select(
          db.runSessions,
        )..where((r) => r.id.equals(open.activityId))).getSingleOrNull();
        if (run != null && run.status != 'running') {
          end = max(open.startAtMs, min(at, run.checkpointAtMs));
        }
      } else {
        final session = await (db.select(
          db.workoutSessions,
        )..where((s) => s.id.equals(open.activityId))).getSingleOrNull();
        if (session != null && session.timerStartedAtMs == null) {
          end = max(open.startAtMs, min(at, session.updatedAtMs));
        }
      }
      await (db.update(db.pulseWindows)..where((w) => w.id.equals(open.id)))
          .write(PulseWindowsCompanion(endAtMs: Value(end)));
    }
    if (id != null) {
      await db
          .into(db.pulseWindows)
          .insert(
            PulseWindowsCompanion.insert(
              id: uuid.v4(),
              activityId: id,
              activityKind: kind!,
              startAtMs: open == null ? min(at, startedAtMs ?? at) : at,
            ),
          );
    }
  });
  Stream<List<HeartSample>> watchActivity(String kind, String id) => db
      .customSelect(
        '''
    SELECT h.* FROM heart_samples h WHERE EXISTS (
      SELECT 1 FROM pulse_windows w WHERE w.activity_kind = ? AND w.activity_id = ?
      AND h.measured_at_ms >= w.start_at_ms AND (w.end_at_ms IS NULL OR h.measured_at_ms < w.end_at_ms)
    ) AND $visiblePulseSql ORDER BY h.measured_at_ms, h.id
  ''',
        variables: [Variable(kind), Variable(id)],
        readsFrom: {
          db.heartSamples,
          db.pulseWindows,
          db.workoutSessions,
          db.runSessions,
        },
      )
      .watch()
      .map((rows) => rows.map((r) => db.heartSamples.map(r.data)).toList());
  Stream<HeartSample?> watchLatestPulse() =>
      (db.select(db.heartSamples)
            ..orderBy([(s) => OrderingTerm.desc(s.measuredAtMs)])
            ..limit(1))
          .watchSingleOrNull();
  Future<void> importPulse(List<Map<String, dynamic>> items) => db.transaction(
    () async {
      for (final item in items) {
        final payload = item['payloadJson'] as String;
        final hash = sha256.convert(utf8.encode(payload)).toString();
        if (hash != item['sha256']) {
          throw const AppFailure('Lectura de pulso corrupta.');
        }
        final data = jsonDecode(payload) as Map<String, dynamic>;
        final id = data['id'] as String, device = data['deviceId'] as String;
        final bpm = data['bpmMilli'] as int, time = data['measuredAtMs'] as int;
        if (data['version'] != 1 ||
            !Uuid.isValidUUID(fromString: id) ||
            !Uuid.isValidUUID(fromString: device) ||
            bpm < 10000 ||
            bpm > 400000 ||
            time <= 0 ||
            time > ms + 60000 ||
            data['simulated'] is! bool) {
          throw const AppFailure('Lectura de pulso inválida.');
        }
        final existing = await (db.select(
          db.heartSamples,
        )..where((s) => s.id.equals(id))).getSingleOrNull();
        if (existing != null) {
          if (existing.payloadSha256 != hash) {
            throw const AppFailure('Conflicto de UUID en lectura del reloj.');
          }
          continue;
        }
        await db
            .into(db.heartSamples)
            .insert(
              HeartSamplesCompanion.insert(
                id: id,
                deviceId: device,
                bpmMilli: bpm,
                measuredAtMs: time,
                simulated: data['simulated'] as bool,
                payloadSha256: hash,
              ),
            );
      }
    },
  );
}
