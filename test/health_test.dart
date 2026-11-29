import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/health.dart';
import 'package:fitness_local_first/domain/health_access.dart';
import 'package:fitness_local_first/features/health/application/health_importer.dart';
import 'package:fitness_local_first/features/health/application/providers.dart';
import 'package:fitness_local_first/features/health/data/health_repository.dart';
import 'package:fitness_local_first/features/health/domain/import_summary.dart';

final from = DateTime.utc(2026, 10, 10), until = DateTime.utc(2026, 10, 14);
Map<String, dynamic> healthRecord(
  String kind,
  String id,
  Map<String, dynamic> data, {
  DateTime? at,
  DateTime? end,
  int modified = 100,
  int offset = -360,
}) => {
  'version': 1,
  'kind': kind,
  'sourcePackage': samsungHealthPackage,
  'externalId': id,
  'startMs': (at ?? DateTime.utc(2026, 10, 12, 12)).millisecondsSinceEpoch,
  'endMs': (end ?? at ?? DateTime.utc(2026, 10, 12, 12)).millisecondsSinceEpoch,
  'offsetMinutes': offset,
  'modifiedMs': modified,
  'data': data,
};

class FakeHealthSource implements HealthSource {
  HealthAccess access = const HealthAccess(available: true);
  HealthAccess afterGrant = const HealthAccess(
    available: true,
    grantedKinds: {'weight'},
  );
  Set<String>? requested;
  bool? requestedHistory;
  bool repeatToken = false;
  final calls = <String>[];
  final records = <Map<String, dynamic>>[];
  @override
  Future<HealthAccess> status() async => access;
  @override
  Future<HealthAccess> authorize(
    Set<String> kinds, {
    required bool history,
  }) async {
    requested = kinds;
    requestedHistory = history;
    return access = afterGrant;
  }

  @override
  Future<HealthPage> readPage(
    String kind,
    DateTime start,
    DateTime endExclusive,
    String? token,
  ) async {
    calls.add(kind);
    return HealthPage(
      token == null ? records.where((r) => r['kind'] == kind).toList() : [],
      repeatToken ? 'same-token' : null,
    );
  }

  @override
  Future<void> openSettings() async {}
}

void main() {
  // The migration comparison intentionally opens independent executors.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late HealthRepository repo;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = HealthRepository(db);
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());

  Future<HealthImportSummary> apply(List<Map<String, dynamic>> rows) async {
    final job = await repo.begin(
      from,
      until,
      rows.map((r) => r['kind'] as String).toSet(),
    );
    await repo.stage(job, rows);
    return repo.finish(job);
  }

  test('stable IDs, idempotence, source updates and stale revisions', () async {
    final first = healthRecord('weight', 'weight-1', {'grams': 70000});
    final id = ImportedHealthRecord.fromMap(first).id;
    expect((await apply([first])).added, 1);
    expect((await apply([first])).unchanged, 1);
    expect(
      (await apply([
        healthRecord('weight', 'weight-1', {'grams': 72000}, modified: 200),
      ])).updated,
      1,
    );
    expect(
      (await apply([
        healthRecord('weight', 'weight-1', {'grams': 71000}, modified: 150),
      ])).stale,
      1,
    );
    final rows = await db.select(db.healthRecords).get();
    expect(rows.single.id, id);
    expect(rows.single.metricValue, 72000);
    final job = await repo.begin(from, until, {'weight'});
    await repo.stage(job, [
      healthRecord('weight', 'weight-1', {'grams': 73000}, modified: 200),
    ]);
    await expectLater(repo.finish(job), throwsA(isA<AppFailure>()));
    expect((await db.select(db.healthRecords).get()).single.metricValue, 72000);
    expect((await db.select(db.healthImportJobs).get()).last.state, 'working');
  });

  test('staging is isolated, interrupted jobs recover and repeated pages do not duplicate', () async {
    final existing = healthRecord('weight', 'old', {'grams': 60000});
    await apply([existing]);
    final next = healthRecord('weight', 'new', {'grams': 65000});
    final job = await repo.begin(from, until, {'weight'});
    await repo.stage(job, [next]);
    await repo.stage(job, [next]);
    expect((await db.select(db.healthRecords).get()).length, 1);
    expect((await db.select(db.healthImportStaging).get()).length, 1);
    await repo.recover();
    expect((await repo.watchLastJob().first)!.state, 'interrupted');
    expect((await apply([existing, next])).added, 1);
    expect((await db.select(db.healthRecords).get()).length, 2);
    expect(await db.select(db.healthImportStaging).get(), isEmpty);
    // An empty read must not erase previously imported history.
    final empty = await repo.begin(from, until, {'weight'});
    await repo.finish(empty);
    expect((await db.select(db.healthRecords).get()).length, 2);
  });

  test(
    'missing source timezone stays idempotent when the phone timezone changes',
    () async {
      final original = healthRecord('weight', 'no-zone', {
        'grams': 70000,
      }, offset: -360)..['offsetDerived'] = true;
      final later = healthRecord('weight', 'no-zone', {
        'grams': 70000,
      }, offset: -240)..['offsetDerived'] = true;
      await apply([original]);
      expect((await apply([later])).unchanged, 1);
      final row = (await db.select(db.healthRecords).get()).single;
      expect(row.offsetMinutes, -360);
      expect(jsonDecode(row.payloadJson)['offsetMinutes'], isNull);
      final recordedZone = healthRecord(
        'weight',
        'no-zone',
        {'grams': 70000},
        offset: -240,
        modified: 200,
      );
      expect((await apply([recordedZone])).updated, 1);
      expect(
        (await db.select(db.healthRecords).get()).single.offsetMinutes,
        -240,
      );
    },
  );

  test('rejects foreign origins, malformed values and unselected categories atomically', () async {
    final job = await repo.begin(from, until, {'weight'});
    final valid = healthRecord('weight', 'weight', {'grams': 65000});
    final foreign = {...valid, 'sourcePackage': 'other.app'};
    await expectLater(
      repo.stage(job, [valid, foreign]),
      throwsA(isA<AppFailure>()),
    );
    expect(await db.select(db.healthImportStaging).get(), isEmpty);
    await expectLater(
      repo.stage(job, [
        healthRecord('heart', 'heart', {'samples': []}),
      ]),
      throwsA(isA<AppFailure>()),
    );
    expect(
      () => ImportedHealthRecord.fromMap(
        healthRecord('weight', 'negative', {'grams': -1}),
      ),
      throwsA(isA<AppFailure>()),
    );
    expect(
      () => ImportedHealthRecord.fromMap(
        healthRecord('steps', 'steps-day:2026-02-31', {
          'count': 1,
          'day': '2026-02-31',
          'aggregation': 'health-connect',
        }),
      ),
      throwsA(isA<AppFailure>()),
    );
  });

  test('charts preserve units, missing energy, source dates and actual heart sample days', () async {
    final a = DateTime.utc(2026, 10, 12, 5, 59),
        b = DateTime.utc(2026, 10, 12, 6, 1);
    await apply([
      healthRecord('steps', 'steps-day:2026-10-12', {
        'count': 8000,
        'day': '2026-10-12',
        'aggregation': 'health-connect',
      }),
      healthRecord('distance', 'distance-day:2026-10-12', {
        'millimeters': 5000000,
        'day': '2026-10-12',
        'aggregation': 'health-connect',
      }),
      healthRecord('weight', 'weight-1', {'grams': 80000}),
      healthRecord('weight', 'weight-2', {
        'grams': 79000,
      }, at: DateTime.utc(2026, 10, 12, 18)),
      healthRecord(
        'heart',
        'pulse',
        {
          'samples': [
            {'timeMs': a.millisecondsSinceEpoch, 'bpm': 60},
            {'timeMs': b.millisecondsSinceEpoch, 'bpm': 80},
          ],
        },
        at: a,
        end: b,
      ),
      healthRecord('nutrition', 'food-unknown', {'energyMilliKcal': null}),
      healthRecord('nutrition', 'food', {'energyMilliKcal': 650000}),
      healthRecord(
        'sleep',
        'sleep',
        {'stages': []},
        at: DateTime.utc(2026, 10, 12, 7),
        end: DateTime.utc(2026, 10, 12, 15),
      ),
      healthRecord('exercise', 'run', {
        'type': 56,
        'label': 'Carrera',
      }, end: DateTime.utc(2026, 10, 12, 12, 30)),
    ]);
    final d = await repo.watchDashboard(from, until).first;
    expect(d.charts['steps']!.single.value, 8000);
    expect(d.charts['distance']!.single.value, 5);
    expect(d.charts['weight']!.single.value, 79);
    expect(d.charts['nutrition']!.single.value, 650);
    expect(d.charts['sleep']!.single.value, 8);
    expect(d.charts['heart']!.map((p) => '${p.day}:${p.value}'), [
      '2026-10-11:60.0',
      '2026-10-12:80.0',
    ]);
    expect(d.counts['exercise'], 1);
    expect(await db.select(db.workoutSessions).get(), isEmpty);
    expect(await db.select(db.mealEntries).get(), isEmpty);
    await apply([
      healthRecord(
        'heart',
        'pulse',
        {
          'samples': [
            {'timeMs': b.millisecondsSinceEpoch, 'bpm': 90},
          ],
        },
        at: a,
        end: b,
        modified: 200,
      ),
    ]);
    expect((await db.select(db.healthHeartSamples).get()).single.bpm, 90);
    await repo.clearCopies();
    expect(await db.select(db.healthRecords).get(), isEmpty);
    expect(await db.select(db.healthHeartSamples).get(), isEmpty);
  });

  test('partial permissions read only granted categories and request history explicitly', () async {
    final source = FakeHealthSource()
      ..records.add(healthRecord('weight', 'w', {'grams': 70000}));
    source.access = const HealthAccess(available: true, historyAvailable: true);
    source.afterGrant = const HealthAccess(
      available: true,
      historyAvailable: true,
      historyGranted: false,
      grantedKinds: {'weight'},
    );
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        healthSourceProvider.overrideWithValue(source),
      ],
    );
    addTearDown(container.dispose);
    final importer = container.read(healthImporterProvider.notifier);
    await Future<void>.delayed(Duration.zero);
    await importer.import(from, until, {'weight', 'sleep'}, history: true);
    expect(source.requested, {'weight', 'sleep'});
    expect(source.requestedHistory, isTrue);
    expect(source.calls, ['weight']);
    expect(
      container.read(healthImporterProvider).message,
      contains('Sin permiso: Sueño'),
    );
    expect(
      container.read(healthImporterProvider).message,
      contains('No se autorizó acceso histórico'),
    );
    expect((await db.select(db.healthRecords).get()).length, 1);
  });

  test(
    'a broken pagination token leaves the existing history unchanged',
    () async {
      final source = FakeHealthSource()
        ..access = const HealthAccess(available: true, grantedKinds: {'weight'})
        ..repeatToken = true
        ..records.add(healthRecord('weight', 'w', {'grams': 70000}));
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          healthSourceProvider.overrideWithValue(source),
        ],
      );
      addTearDown(container.dispose);
      final importer = container.read(healthImporterProvider.notifier);
      await Future<void>.delayed(Duration.zero);
      await importer.import(from, until, {'weight'}, history: false);
      expect(await db.select(db.healthRecords).get(), isEmpty);
      expect((await repo.watchLastJob().first)!.state, 'interrupted');
      expect(container.read(healthImporterProvider).busy, isFalse);
    },
  );

  test(
    'v3 to v7 keeps complete strength data, meals, runs and device identity',
    () async {
      final dir = await Directory.systemTemp.createTemp('ritmo-v3-');
      final file = File('${dir.path}/v3.sqlite');
      final raw = sqlite3.open(file.path);
      raw.execute(await File('test/fixtures/schema_v3.sql').readAsString());
      raw.execute(
        "INSERT INTO local_metadata VALUES ('device_id','preserved')",
      );
      raw.execute(
        "INSERT INTO workout_sessions(id,title,status,started_at_ms,started_offset_minutes,completed_at_ms,created_at_ms,updated_at_ms,revision,origin_device_id,performed_on,focus,elapsed_ms) VALUES('s','Pecho','completed',1000,-360,2000,1000,2000,3,'preserved','2026-10-12','Pecho',60000)",
      );
      raw.execute(
        "INSERT INTO exercise_catalog VALUES('c','Press','press','Pecho')",
      );
      raw.execute(
        "INSERT INTO session_exercises VALUES('e','s','Press',0,1000,'Pecho','c')",
      );
      raw.execute(
        "INSERT INTO workout_sets VALUES('set','e',0,10,20412,1000,45000)",
      );
      raw.execute(
        "INSERT INTO run_sessions VALUES('r','2026-10-12','manual','completed',1800000,NULL,5000000,1000,1000)",
      );
      raw.execute(
        "INSERT INTO meal_entries VALUES('m','2026-10-12','Pollo','',650,'Comida','eaten',NULL,1000)",
      );
      raw.close();
      final migrated = AppDatabase(NativeDatabase(file));
      try {
        expect(
          (await migrated.select(migrated.workoutSets).get())
              .single
              .weightMilliLb,
          45000,
        );
        expect(
          (await migrated.select(migrated.runSessions).get()).single.distanceMm,
          5000000,
        );
        expect(
          (await migrated.select(migrated.mealEntries).get()).single.kcal,
          650,
        );
        expect(
          (await migrated.select(migrated.localMetadata).get()).single.value,
          'preserved',
        );
        final target = HealthRepository(migrated);
        final job = await target.begin(from, until, {'weight'});
        await target.stage(job, [
          healthRecord('weight', 'w', {'grams': 70000}),
        ]);
        await target.finish(job);
        expect(
          (await migrated.select(migrated.healthRecords).get())
              .single
              .metricValue,
          70000,
        );
        expect(
          await migrated.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
        expect(
          (await migrated.customSelect('PRAGMA user_version').get())
              .single
              .data
              .values
              .single,
          9,
        );
      } finally {
        await migrated.close();
        await dir.delete(recursive: true);
      }
    },
  );
}
