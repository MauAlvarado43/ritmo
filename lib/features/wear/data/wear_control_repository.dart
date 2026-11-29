import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/workouts/data/training_guide_repository.dart';
import 'package:fitness_local_first/features/wear/domain/wear_snapshot.dart';

/// Single writer, explicit handoff generation; a stale device cannot overwrite it.
class WearControlRepository {
  WearControlRepository(this.db);
  final AppDatabase db;
  Future<String> device() async {
    final row = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals('device_id'))).getSingleOrNull();
    if (row != null) return row.value;
    final id = const Uuid().v4();
    await db
        .into(db.localMetadata)
        .insertOnConflictUpdate(
          LocalMetadataCompanion.insert(key: 'device_id', value: id),
        );
    return id;
  }

  Future<Map<String, dynamic>> owner(String id) async {
    final r = await (db.select(
      db.wearReceipts,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (r == null || !['workout', 'run'].contains(r.kind)) {
      return {
        'owner': 'phone',
        'ownerGeneration': 0,
        'writerDeviceId': await device(),
      };
    }
    final s = (jsonDecode(r.payloadJson) as Map)['session'] as Map;
    return {
      'owner': r.state == 'phone_owned' ? 'phone' : 'watch',
      'ownerGeneration': s['ownerGeneration'] ?? 0,
      'writerDeviceId': s['writerDeviceId'] ?? s['originDeviceId'],
    };
  }

  Future<Map<String, Object?>?> phoneSession() async {
    final workoutId = await WorkoutRepository(db).activeId();
    final run = workoutId == null
        ? await (db.select(db.runSessions)..where(
                (r) =>
                    r.status.isNotValue('completed') & r.deletedAtMs.isNull(),
              ))
              .getSingleOrNull()
        : null;
    final id = workoutId ?? run?.id;
    if (id == null) return null;
    final receipt = await (db.select(
      db.wearReceipts,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (receipt?.state == 'applied') {
      return Map<String, Object?>.from(jsonDecode(receipt!.payloadJson) as Map);
    }
    return envelope(id);
  }

  Future<Map<String, Object?>> envelope(String id) async {
    final w = await WorkoutRepository(db).getWorkout(id);
    if (w == null) return runEnvelope(id);
    final ownership = await owner(id),
        guide = await TrainingGuideRepository(db).get(id);
    final selected = w.exercises
        .where((e) => e.id == guide.selectedId)
        .firstOrNull;
    final windows = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals('exercise-windows:$id'))).getSingleOrNull();
    final updated = max(w.updatedAtMs, DateTime.now().millisecondsSinceEpoch);
    final pulses =
        await (db.select(db.pulseWindows)
              ..where(
                (p) =>
                    p.activityId.equals(id) & p.activityKind.equals('workout'),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.startAtMs)]))
            .get();
    final closed = pulses
        .where((p) => p.endAtMs != null && p.endAtMs! <= updated)
        .toList();
    final open = pulses.where((p) => p.endAtMs == null).firstOrNull;
    final started = w.timerStartedAtMs;
    // A running segment ID is stable across repeated catalog publications.
    final segmentKey = 'wear-segment:$id:${started ?? 0}';
    var segment = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals(segmentKey))).getSingleOrNull();
    if (segment == null) {
      await db
          .into(db.localMetadata)
          .insertOnConflictUpdate(
            LocalMetadataCompanion.insert(
              key: segmentKey,
              value: const Uuid().v4(),
            ),
          );
      segment = await (db.select(
        db.localMetadata,
      )..where((m) => m.key.equals(segmentKey))).getSingle();
    }
    return {
      'version': 2,
      'kind': 'workout',
      'session': {
        ...w.toJson(),
        ...ownership,
        'updatedAtMs': updated,
        'segments': [
          for (final p in closed)
            {'id': p.id, 'startAtMs': p.startAtMs, 'endAtMs': p.endAtMs},
        ],
        'currentSegmentId': open?.id ?? segment.value,
        'uiPhase': guide.phase,
        'selectedExerciseId': guide.selectedId,
        'extraSet': guide.extra,
        'restElapsedMs': guide.restElapsedMs,
        'exerciseWindows': windows == null ? [] : jsonDecode(windows.value),
        'exercises': [
          for (final e in w.exercises)
            {
              ...e.toJson(),
              'lastReps': selected?.id == e.id
                  ? guide.repetitions
                  : e.sets.lastOrNull?.repetitions ?? e.targetReps ?? 10,
              'lastMilliLb': selected?.id == e.id
                  ? guide.milliLb
                  : e.sets.lastOrNull?.loadMilliLb ?? e.defaultMilliLb ?? 0,
              'targetSets': e.targetSets,
              'targetReps': e.targetReps,
              'defaultMilliLb': e.defaultMilliLb ?? 0,
              'sets': [
                for (var i = 0; i < e.sets.length; i++)
                  {...e.sets[i].toJson(), 'position': i},
              ],
            },
        ],
      },
    };
  }

  Future<Map<String, Object?>> runEnvelope(String id) async {
    final r = await (db.select(
      db.runSessions,
    )..where((r) => r.id.equals(id))).getSingle();
    final receipt = await (db.select(
      db.wearReceipts,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    final previous = receipt == null
        ? null
        : (jsonDecode(receipt.payloadJson) as Map)['session'] as Map;
    final ownership = await owner(id), metaKey = 'run-wire:$id';
    final row = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals(metaKey))).getSingleOrNull();
    final meta = row == null
        ? <String, dynamic>{}
        : jsonDecode(row.value) as Map<String, dynamic>;
    final signature = jsonEncode(r.toJson());
    var revision = max(meta['revision'] as int? ?? 0, receipt?.revision ?? 0);
    if (meta['signature'] != signature) revision++;
    if (meta['signature'] != signature || meta['revision'] != revision) {
      await db
          .into(db.localMetadata)
          .insertOnConflictUpdate(
            LocalMetadataCompanion.insert(
              key: metaKey,
              value: jsonEncode({'revision': revision, 'signature': signature}),
            ),
          );
    }
    final updated = max(
      r.checkpointAtMs,
      DateTime.now().millisecondsSinceEpoch,
    );
    final pulses =
        await (db.select(db.pulseWindows)
              ..where(
                (p) => p.activityId.equals(id) & p.activityKind.equals('run'),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.startAtMs)]))
            .get();
    final key = 'wear-segment:$id:${r.timerStartedAtMs ?? 0}';
    var segment = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals(key))).getSingleOrNull();
    if (segment == null) {
      await db
          .into(db.localMetadata)
          .insertOnConflictUpdate(
            LocalMetadataCompanion.insert(key: key, value: const Uuid().v4()),
          );
      segment = await (db.select(
        db.localMetadata,
      )..where((m) => m.key.equals(key))).getSingle();
    }
    return {
      'version': 2,
      'kind': 'run',
      'session': {
        'id': id,
        'originDeviceId': previous?['originDeviceId'] ?? await device(),
        'title': previous?['title'] ?? 'Carrera',
        'status': r.status == 'completed' ? 'completed' : 'in_progress',
        'revision': revision,
        'startedAtMs': r.createdAtMs,
        'createdAtMs': r.createdAtMs,
        'updatedAtMs': updated,
        'startedOffsetMinutes':
            previous?['startedOffsetMinutes'] ??
            DateTime.fromMillisecondsSinceEpoch(r.createdAtMs)
                .timeZoneOffset
                .inMinutes,
        'performedOn': r.performedOn,
        'completedAtMs': r.status == 'completed' ? r.checkpointAtMs : null,
        'elapsedMs': r.elapsedMs,
        'timerStartedAtMs': r.timerStartedAtMs,
        'distanceMm': r.distanceMm,
        'distanceSource': r.source == 'gps'
            ? 'phone-gps'
            : previous?['distanceSource'] ?? 'manual',
        ...ownership,
        'segments': [
          for (final p in pulses.where((p) => p.endAtMs != null))
            {'id': p.id, 'startAtMs': p.startAtMs, 'endAtMs': p.endAtMs},
        ],
        'currentSegmentId':
            pulses.where((p) => p.endAtMs == null).firstOrNull?.id ??
            segment.value,
        'exercises': [],
        'uiPhase': 'pick',
        'selectedExerciseId': null,
      },
    };
  }

  Future<String> acceptRequest(
    String payload,
    String hash,
  ) => db.transaction(() async {
    if (utf8.encode(payload).length > 4096 ||
        sha256.convert(utf8.encode(payload)).toString() != hash) {
      WearSnapshot.invalid();
    }
    final request = jsonDecode(payload) as Map<String, dynamic>;
    if (request['version'] != 1 ||
        request['kind'] != 'control' ||
        request['action'] != 'take-watch') {
      WearSnapshot.invalid();
    }
    WearSnapshot.uuid(request['id']);
    WearSnapshot.uuid(request['activityId']);
    WearSnapshot.uuid(request['originDeviceId']);
    WearSnapshot.integer(request['ownerGeneration'], 0, 2147483646);
    final requestId = request['id'] as String,
        id = request['activityId'] as String;
    final receipt = await (db.select(
      db.wearReceipts,
    )..where((r) => r.id.equals(requestId))).getSingleOrNull();
    if (receipt != null) {
      if (receipt.kind != 'control' || receipt.sha256 != hash) {
        WearSnapshot.invalid();
      }
      return receipt.state;
    }
    final current = await owner(id),
        w = await WorkoutRepository(db).getWorkout(id);
    var result = 'rejected';
    final run = w == null
        ? await (db.select(
            db.runSessions,
          )..where((r) => r.id.equals(id))).getSingleOrNull()
        : null;
    final available = w != null
        ? !w.isCompleted && w.exercises.isNotEmpty
        : run != null && run.status != 'completed' && run.deletedAtMs == null;
    if (available &&
        current['owner'] == 'phone' &&
        current['ownerGeneration'] == request['ownerGeneration']) {
      final now = max(
        w?.updatedAtMs ?? run!.checkpointAtMs,
        DateTime.now().millisecondsSinceEpoch,
      );
      if (w != null) {
        await WorkoutRepository(db).checkpointForTransfer(id);
      } else {
        await (db.update(db.runSessions)..where((r) => r.id.equals(id))).write(
          RunSessionsCompanion(
            elapsedMs: Value(
              run!.elapsedMs +
                  (run.timerStartedAtMs == null
                      ? 0
                      : max(0, now - run.timerStartedAtMs!)),
            ),
            timerStartedAtMs: Value(run.timerStartedAtMs == null ? null : now),
            checkpointAtMs: Value(now),
          ),
        );
      }
      await (db.update(db.pulseWindows)
            ..where((p) => p.activityId.equals(id) & p.endAtMs.isNull()))
          .write(PulseWindowsCompanion(endAtMs: Value(now)));
      final grant = await envelope(id),
          s = grant['session'] as Map<String, Object?>;
      s['owner'] = 'watch';
      s['ownerGeneration'] = (current['ownerGeneration'] as int) + 1;
      s['writerDeviceId'] = request['originDeviceId'];
      final json = jsonEncode(grant);
      await db
          .into(db.wearReceipts)
          .insertOnConflictUpdate(
            WearReceiptsCompanion.insert(
              id: id,
              revision: s['revision'] as int,
              payloadJson: json,
              sha256: sha256.convert(utf8.encode(json)).toString(),
              state: 'applied',
              kind: grant['kind'] as String,
            ),
          );
      result = 'applied';
    }
    await db
        .into(db.wearReceipts)
        .insert(
          WearReceiptsCompanion.insert(
            id: requestId,
            revision: 1,
            payloadJson: payload,
            sha256: hash,
            state: result,
            kind: 'control',
          ),
        );
    return result;
  });
  Future<void> requestPhone(String id) => db.transaction(() async {
    final current = await owner(id);
    if (current['owner'] != 'watch') return;
    await db
        .into(db.localMetadata)
        .insertOnConflictUpdate(
          LocalMetadataCompanion.insert(
            key: 'handoff-to-phone:$id',
            value: jsonEncode({
              'id': const Uuid().v4(),
              'activityId': id,
              'ownerGeneration': current['ownerGeneration'],
            }),
          ),
        );
  });
  Future<Map<String, Object?>?> pendingPhoneHandoff(String? id) async {
    if (id == null) return null;
    final r = await (db.select(
      db.localMetadata,
    )..where((m) => m.key.equals('handoff-to-phone:$id'))).getSingleOrNull();
    return r == null
        ? null
        : {
            ...Map<String, Object?>.from(jsonDecode(r.value) as Map),
            'writerDeviceId': await device(),
          };
  }
}
