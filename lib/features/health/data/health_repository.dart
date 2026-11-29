import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/chart_value.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/health.dart';
import 'package:fitness_local_first/features/health/domain/dashboard.dart';
import 'package:fitness_local_first/features/health/domain/import_summary.dart';

class HealthRepository {
  HealthRepository(this.db, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() clock;

  Future<void> recover() => db.transaction(() async {
    await (db.update(
      db.healthImportJobs,
    )..where((j) => j.state.equals('working'))).write(
      HealthImportJobsCompanion(
        state: const Value('interrupted'),
        finishedAtMs: Value(clock().millisecondsSinceEpoch),
        summaryJson: const Value(
          '{"message":"La importación se interrumpió. Reintenta el mismo período."}',
        ),
      ),
    );
  });

  Future<String> begin(
    DateTime start,
    DateTime endExclusive,
    Set<String> kinds,
  ) => db.transaction(() async {
    if (start.compareTo(endExclusive) >= 0 ||
        kinds.isEmpty ||
        !kinds.every(healthKinds.containsKey)) {
      throw const AppFailure('Elige un período y al menos una categoría.');
    }
    if ((await (db.select(
      db.healthImportJobs,
    )..where((j) => j.state.equals('working'))).get()).isNotEmpty) {
      throw const AppFailure('Ya hay una importación en curso.');
    }
    await db.delete(db.healthImportStaging).go();
    final id = const Uuid().v4();
    await db
        .into(db.healthImportJobs)
        .insert(
          HealthImportJobsCompanion.insert(
            id: id,
            state: 'working',
            startedAtMs: clock().millisecondsSinceEpoch,
            requestJson: jsonEncode({
              'startMs': start.millisecondsSinceEpoch,
              'endMs': endExclusive.millisecondsSinceEpoch,
              'kinds': kinds.toList(),
            }),
          ),
        );
    return id;
  });

  Future<HealthImportJob> _working(String jobId) async {
    final job = await (db.select(
      db.healthImportJobs,
    )..where((j) => j.id.equals(jobId))).getSingle();
    if (job.state != 'working') {
      throw const AppFailure('Esta importación ya no está activa.');
    }
    return job;
  }

  Future<void> stage(String jobId, List<Map<String, dynamic>> page) =>
      db.transaction(() async {
        final job = await _working(jobId);
        final request = jsonDecode(job.requestJson) as Map;
        final records = page.map(ImportedHealthRecord.fromMap).toList();
        for (final record in records) {
          if (!(request['kinds'] as List).contains(record.kind)) {
            throw const AppFailure('Categoría no seleccionada.');
          }
          // SDK interval reads may overlap the boundary. Use record start consistently.
          if ((record.kind == 'heart' ? record.endMs : record.startMs) <
                  (request['startMs'] as int) ||
              record.startMs >= (request['endMs'] as int)) {
            continue;
          }
          final old =
              await (db.select(db.healthImportStaging)..where(
                    (r) =>
                        r.jobId.equals(job.id) & r.recordId.equals(record.id),
                  ))
                  .getSingleOrNull();
          if (old != null) {
            final prior = ImportedHealthRecord.fromMap(
              Map<String, dynamic>.from(jsonDecode(old.envelopeJson) as Map),
            );
            if (record.modifiedMs < prior.modifiedMs) continue;
            if (record.modifiedMs == prior.modifiedMs &&
                record.hash != prior.hash) {
              throw const AppFailure(
                'Health Connect entregó versiones incompatibles de un registro. Reintenta.',
              );
            }
          }
          await db
              .into(db.healthImportStaging)
              .insertOnConflictUpdate(
                HealthImportStagingCompanion.insert(
                  jobId: job.id,
                  recordId: record.id,
                  envelopeJson: jsonEncode(record.envelope),
                ),
              );
        }
      });

  Future<HealthImportSummary> finish(String jobId) => db.transaction(() async {
    await _working(jobId);
    var added = 0, updated = 0, unchanged = 0, stale = 0;
    String? cursor;
    while (true) {
      final query = db.select(db.healthImportStaging)
        ..where((s) => s.jobId.equals(jobId));
      if (cursor != null) {
        query.where((s) => s.recordId.isBiggerThanValue(cursor!));
      }
      query
        ..orderBy([(s) => OrderingTerm.asc(s.recordId)])
        ..limit(250);
      final page = await query.get();
      if (page.isEmpty) break;
      for (final staged in page) {
        final r = ImportedHealthRecord.fromMap(
          Map<String, dynamic>.from(jsonDecode(staged.envelopeJson) as Map),
        );
        final prior = await (db.select(
          db.healthRecords,
        )..where((h) => h.id.equals(r.id))).getSingleOrNull();
        if (prior != null && prior.payloadSha256 == r.hash) {
          unchanged++;
          if (r.modifiedMs > prior.sourceModifiedAtMs) {
            await (db.update(
              db.healthRecords,
            )..where((h) => h.id.equals(r.id))).write(
              HealthRecordsCompanion(sourceModifiedAtMs: Value(r.modifiedMs)),
            );
          }
          continue;
        }
        if (prior != null && r.modifiedMs < prior.sourceModifiedAtMs) {
          stale++;
          continue;
        }
        if (prior != null && r.modifiedMs == prior.sourceModifiedAtMs) {
          throw const AppFailure(
            'Un registro cambió sin una revisión más reciente. Se conservó el histórico anterior.',
          );
        }
        await db
            .into(db.healthRecords)
            .insertOnConflictUpdate(
              HealthRecordsCompanion.insert(
                id: r.id,
                kind: r.kind,
                sourcePackage: r.sourcePackage,
                externalId: r.externalId,
                startAtMs: r.startMs,
                endAtMs: r.endMs,
                offsetMinutes: r.offsetMinutes,
                sourceModifiedAtMs: r.modifiedMs,
                payloadJson: r.payloadJson,
                payloadSha256: r.hash,
                importedAtMs: clock().millisecondsSinceEpoch,
                metricValue: Value(r.metricValue),
                sampleCount: Value(r.sampleCount),
              ),
            );
        if (r.kind == 'heart') {
          await (db.delete(
            db.healthHeartSamples,
          )..where((s) => s.recordId.equals(r.id))).go();
          final samples = r.data['samples'] as List;
          await db.batch(
            (b) => b.insertAll(db.healthHeartSamples, [
              for (var i = 0; i < samples.length; i++)
                HealthHeartSamplesCompanion.insert(
                  recordId: r.id,
                  position: i,
                  measuredAtMs: (samples[i] as Map)['timeMs'] as int,
                  bpm: (samples[i] as Map)['bpm'] as int,
                ),
            ]),
          );
        }
        if (prior == null) {
          added++;
        } else {
          updated++;
        }
      }
      cursor = page.last.recordId;
    }
    final result = HealthImportSummary(added, updated, unchanged, stale);
    await (db.update(
      db.healthImportJobs,
    )..where((j) => j.id.equals(jobId))).write(
      HealthImportJobsCompanion(
        state: const Value('complete'),
        finishedAtMs: Value(clock().millisecondsSinceEpoch),
        summaryJson: Value(jsonEncode(result.toJson())),
      ),
    );
    await (db.delete(
      db.healthImportStaging,
    )..where((s) => s.jobId.equals(jobId))).go();
    return result;
  });

  Future<void> interrupt(String jobId, String message) async {
    await (db.update(
      db.healthImportJobs,
    )..where((j) => j.id.equals(jobId) & j.state.equals('working'))).write(
      HealthImportJobsCompanion(
        state: const Value('interrupted'),
        finishedAtMs: Value(clock().millisecondsSinceEpoch),
        summaryJson: Value(jsonEncode({'message': message})),
      ),
    );
  }

  Future<void> clearCopies() => db.transaction(() async {
    if ((await (db.select(
      db.healthImportJobs,
    )..where((j) => j.state.equals('working'))).get()).isNotEmpty) {
      throw const AppFailure('Espera a que termine la importación.');
    }
    await db.delete(db.healthImportStaging).go();
    await db.delete(db.healthRecords).go();
    await db.delete(db.healthImportJobs).go();
  });

  Stream<HealthImportJob?> watchLastJob() =>
      (db.select(db.healthImportJobs)
            ..orderBy([
              (j) => OrderingTerm.desc(j.startedAtMs),
              (j) => OrderingTerm.desc(j.id),
            ])
            ..limit(1))
          .watchSingleOrNull();

  Stream<HealthDashboard> watchDashboard(DateTime start, DateTime end) {
    return db
        .customSelect(
          '''SELECT id, kind, start_at_ms, end_at_ms, offset_minutes, metric_value, sample_count
      FROM health_records WHERE kind != 'heart' AND start_at_ms >= ? AND start_at_ms < ?
      UNION ALL SELECT h.id, 'heart', p.measured_at_ms, p.measured_at_ms, h.offset_minutes, p.bpm, 1
      FROM health_heart_samples p JOIN health_records h ON h.id = p.record_id
      WHERE p.measured_at_ms >= ? AND p.measured_at_ms < ? ORDER BY start_at_ms, id''',
          variables: [
            Variable(start.millisecondsSinceEpoch),
            Variable(end.millisecondsSinceEpoch),
            Variable(start.millisecondsSinceEpoch),
            Variable(end.millisecondsSinceEpoch),
          ],
          readsFrom: {db.healthRecords, db.healthHeartSamples},
        )
        .watch()
        .map((rows) {
          final counts = <String, int>{},
              total = <String, int>{},
              days = <String, Map<String, int>>{},
              heartCounts = <String, int>{};
          for (final row in rows) {
            final kind = row.read<String>('kind');
            final day = dateKey(
              DateTime.fromMillisecondsSinceEpoch(
                row.read<int>('start_at_ms'),
                isUtc: true,
              ).add(Duration(minutes: row.read<int>('offset_minutes'))),
            );
            counts.update(kind, (n) => n + 1, ifAbsent: () => 1);
            final value = row.readNullable<int>('metric_value');
            if (value == null) continue;
            total.update(kind, (v) => v + value, ifAbsent: () => value);
            final map = days.putIfAbsent(kind, () => {});
            if (kind == 'weight') {
              map[day] = value;
            } else {
              map.update(day, (v) => v + value, ifAbsent: () => value);
            }
            if (kind == 'heart') {
              heartCounts.update(
                day,
                (v) => v + row.read<int>('sample_count'),
                ifAbsent: () => row.read<int>('sample_count'),
              );
            }
          }
          final charts = <String, List<ChartValue>>{};
          for (final entry in days.entries) {
            final sorted = entry.value.keys.toList()..sort();
            charts[entry.key] = [
              for (final day in sorted)
                ChartValue(day, switch (entry.key) {
                  'weight' => entry.value[day]! / 1000,
                  'heart' => entry.value[day]! / heartCounts[day]!,
                  'sleep' => entry.value[day]! / 3600000,
                  'nutrition' => entry.value[day]! / 1000,
                  'distance' => entry.value[day]! / 1000000,
                  _ => entry.value[day]!.toDouble(),
                }),
            ];
          }
          return HealthDashboard(counts, total, charts);
        });
  }

  Stream<List<HealthRecord>> watchRecent(DateTime start, DateTime end) =>
      (db.select(db.healthRecords)
            ..where(
              (r) =>
                  r.startAtMs.isBiggerOrEqualValue(
                    start.millisecondsSinceEpoch,
                  ) &
                  r.startAtMs.isSmallerThanValue(end.millisecondsSinceEpoch),
            )
            ..orderBy([(r) => OrderingTerm.desc(r.startAtMs)])
            ..limit(100))
          .watch();
}
