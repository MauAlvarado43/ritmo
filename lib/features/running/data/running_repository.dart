import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/running.dart';

class RunningRepository {
  RunningRepository(this.db, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() now;
  static const uuid = Uuid();
  int get ms => now().millisecondsSinceEpoch;
  Stream<List<RunSession>> watchRuns() =>
      (db.select(db.runSessions)
            ..where((r) => r.deletedAtMs.isNull())
            ..orderBy([
              (r) => OrderingTerm.desc(r.performedOn),
              (r) => OrderingTerm.desc(r.createdAtMs),
            ]))
          .watch();
  Future<bool> remote(String id) async =>
      (await (db.select(
        db.wearReceipts,
      )..where((r) => r.id.equals(id))).getSingleOrNull())?.state ==
      'applied';
  Future<void> local(String id) async {
    if (await remote(id)) {
      throw const AppFailure(
        'Esta carrera se registra en el reloj. Solicita el control antes de continuar.',
      );
    }
  }

  Future<RunSession?> activeRun() async {
    final rows =
        await (db.select(db.runSessions)..where(
              (r) => r.status.isNotValue('completed') & r.deletedAtMs.isNull(),
            ))
            .get();
    for (final r in rows) {
      if (!await remote(r.id)) return r;
    }
    return null;
  }

  Future<String> manualRun(String day, int elapsedMs, int distanceMm) async {
    parseDay(day);
    if (elapsedMs <= 0 ||
        elapsedMs > 604800000 ||
        distanceMm <= 0 ||
        distanceMm > 1000000000) {
      throw const AppFailure('Tiempo o distancia inválidos.');
    }
    final id = uuid.v4();
    await db
        .into(db.runSessions)
        .insert(
          RunSessionsCompanion.insert(
            id: id,
            performedOn: day,
            source: 'manual',
            status: 'completed',
            elapsedMs: elapsedMs,
            distanceMm: distanceMm,
            createdAtMs: ms,
            checkpointAtMs: ms,
          ),
        );
    return id;
  }

  Future<RunSession> startGps() => db.transaction(() async {
    final remoteActive =
        await (db.select(db.runSessions)..where(
              (r) => r.status.isNotValue('completed') & r.deletedAtMs.isNull(),
            ))
            .get();
    for (final r in remoteActive) {
      await local(r.id);
    }
    final existing = await activeRun();
    if (existing != null) return existing;
    final id = uuid.v4(), time = ms;
    await db
        .into(db.runSessions)
        .insert(
          RunSessionsCompanion.insert(
            id: id,
            performedOn: dateKey(now()),
            source: 'gps',
            status: 'running',
            elapsedMs: 0,
            timerStartedAtMs: Value(time),
            distanceMm: 0,
            createdAtMs: time,
            checkpointAtMs: time,
          ),
        );
    return getRun(id);
  });
  Future<RunSession> usePhoneGps(String id) async {
    await local(id);
    await (db.update(db.runSessions)..where((r) => r.id.equals(id))).write(
      const RunSessionsCompanion(source: Value('gps')),
    );
    return getRun(id);
  }

  Future<RunSession> getRun(String id) =>
      (db.select(db.runSessions)..where((r) => r.id.equals(id))).getSingle();
  Future<RunSession> pauseRun(String id, {bool recovery = false}) =>
      db.transaction(() async {
        await local(id);
        final r = await getRun(id);
        if (r.status != 'running' || await remote(id)) return r;
        final time = recovery ? min(ms, r.checkpointAtMs) : ms;
        await (db.update(
          db.runSessions,
        )..where((row) => row.id.equals(id))).write(
          RunSessionsCompanion(
            status: const Value('paused'),
            timerStartedAtMs: const Value(null),
            elapsedMs: Value(r.elapsedMs + max(0, time - r.timerStartedAtMs!)),
            checkpointAtMs: Value(time),
          ),
        );
        return getRun(id);
      });
  Future<RunSession> resumeRun(String id) => db.transaction(() async {
    await local(id);
    final r = await getRun(id);
    if (r.status == 'completed') {
      throw const AppFailure('Esta carrera ya está finalizada.');
    }
    if (r.status == 'running') return r;
    await (db.update(db.runSessions)..where((row) => row.id.equals(id))).write(
      RunSessionsCompanion(
        status: const Value('running'),
        timerStartedAtMs: Value(ms),
        checkpointAtMs: Value(ms),
      ),
    );
    return getRun(id);
  });
  Future<void> checkpoint(String id) async {
    if (await remote(id)) return;
    await (db.update(db.runSessions)
          ..where((r) => r.id.equals(id) & r.status.equals('running')))
        .write(RunSessionsCompanion(checkpointAtMs: Value(ms)));
  }

  Future<RunSession> recordFix(String id, GpsFix fix, int deltaMm) =>
      db.transaction(() async {
        final r = await getRun(id);
        if (r.status != 'running' || await remote(id)) return r;
        if (!fix.valid || deltaMm < 0 || deltaMm > 1000000) {
          throw const AppFailure('Punto GPS inválido.');
        }
        await db
            .into(db.runPoints)
            .insert(
              RunPointsCompanion.insert(
                id: uuid.v4(),
                runId: id,
                latitude: fix.latitude,
                longitude: fix.longitude,
                accuracy: fix.accuracy,
                measuredAtMs: fix.atMs,
                deltaMm: deltaMm,
              ),
            );
        await (db.update(
          db.runSessions,
        )..where((row) => row.id.equals(id))).write(
          RunSessionsCompanion(
            distanceMm: Value(r.distanceMm + deltaMm),
            checkpointAtMs: Value(ms),
          ),
        );
        return getRun(id);
      });
  Future<void> finishRun(String id) => db.transaction(() async {
    final r = await getRun(id);
    if (r.status == 'completed') return;
    await local(id);
    final elapsed =
        r.elapsedMs +
        (r.timerStartedAtMs == null ? 0 : max(0, ms - r.timerStartedAtMs!));
    if (elapsed == 0) {
      throw const AppFailure('La carrera debe tener tiempo registrado.');
    }
    await (db.update(db.runSessions)..where((row) => row.id.equals(id))).write(
      RunSessionsCompanion(
        status: const Value('completed'),
        timerStartedAtMs: const Value(null),
        elapsedMs: Value(elapsed.toInt()),
        checkpointAtMs: Value(ms),
      ),
    );
  });

  /// Stop the clock and retain the ID so an old transfer cannot revive it.
  Future<void> remove(String id) => db.transaction(() async {
    final r = await (db.select(
      db.runSessions,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (r == null || r.deletedAtMs != null) return;
    final time = max(ms, r.checkpointAtMs);
    await (db.update(db.runSessions)..where((r) => r.id.equals(id))).write(
      RunSessionsCompanion(
        status: const Value('completed'),
        timerStartedAtMs: const Value(null),
        elapsedMs: Value(
          r.elapsedMs +
              (r.timerStartedAtMs == null
                  ? 0
                  : max(0, time - r.timerStartedAtMs!)),
        ),
        checkpointAtMs: Value(time),
        deletedAtMs: Value(time),
      ),
    );
    final windows =
        await (db.select(db.pulseWindows)..where(
              (w) =>
                  w.activityKind.equals('run') &
                  w.activityId.equals(id) &
                  w.endAtMs.isNull(),
            ))
            .get();
    for (final window in windows) {
      await (db.update(
        db.pulseWindows,
      )..where((w) => w.id.equals(window.id))).write(
        PulseWindowsCompanion(endAtMs: Value(max(time, window.startAtMs))),
      );
    }
  });
}
