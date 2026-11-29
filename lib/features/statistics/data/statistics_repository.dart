import 'package:drift/drift.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/chart_value.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/statistics.dart';
import 'package:fitness_local_first/features/pulse/data/pulse_queries.dart';
import 'package:fitness_local_first/features/sleep/data/sleep_repository.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';

class StatsRepository {
  StatsRepository(this.db);
  final AppDatabase db;

  Stream<Object> watchSourceChanges() => db
      .customSelect(
        'SELECT (SELECT COUNT(*) FROM meal_entries) + (SELECT COUNT(*) FROM run_sessions) + (SELECT COUNT(*) FROM heart_samples) AS n',
        readsFrom: {
          db.mealEntries,
          db.runSessions,
          db.heartSamples,
          db.pulseWindows,
          db.workoutSessions,
          db.workoutSets,
          db.sessionExercises,
          db.bodyMeasurements,
          db.sleepEntries,
          db.healthRecords,
          db.waterEntries,
        },
      )
      .watchSingle()
      .map((_) => Object());

  Future<Stats> load(int period, DateTime end) => db.transaction(() async {
    final first = DateTime(
      end.year,
      end.month,
      end.day,
    ).subtract(Duration(days: period - 1));
    final start = dateKey(first), last = dateKey(end);
    final rows = await db
        .customSelect(
          '''SELECT s.performed_on AS day, COUNT(w.id) AS series FROM workout_sessions s
      LEFT JOIN session_exercises e ON e.session_id = s.id LEFT JOIN workout_sets w ON w.exercise_id = e.id
      WHERE s.status = 'completed' AND s.deleted_at_ms IS NULL AND s.performed_on BETWEEN ? AND ? GROUP BY s.performed_on''',
          variables: [Variable(start), Variable(last)],
        )
        .get();
    final series = {
      for (final r in rows)
        r.read<String>('day'): r.read<int>('series').toDouble(),
    };
    final sessionCount = await db
        .customSelect(
          "SELECT COUNT(*) AS n FROM workout_sessions WHERE status = 'completed' AND deleted_at_ms IS NULL AND performed_on BETWEEN ? AND ?",
          variables: [Variable(start), Variable(last)],
        )
        .getSingle();
    final runs =
        await (db.select(db.runSessions)..where(
              (r) =>
                  r.status.equals('completed') &
                  r.deletedAtMs.isNull() &
                  r.performedOn.isBetweenValues(start, last),
            ))
            .get();
    final meals =
        await (db.select(db.mealEntries)..where(
              (m) =>
                  m.status.equals('eaten') &
                  m.performedOn.isBetweenValues(start, last),
            ))
            .get();
    final runMap = <String, double>{}, mealMap = <String, double>{};
    for (final r in runs) {
      runMap.update(
        r.performedOn,
        (v) => v + r.distanceMm / 1000000,
        ifAbsent: () => r.distanceMm / 1000000,
      );
    }
    for (final m in meals) {
      mealMap.update(
        m.performedOn,
        (v) => v + m.kcal,
        ifAbsent: () => m.kcal.toDouble(),
      );
    }
    final groupRows = await db
        .customSelect(
          '''SELECT e.muscle_group AS g, COUNT(w.id) AS n FROM session_exercises e
      JOIN workout_sessions s ON s.id = e.session_id JOIN workout_sets w ON w.exercise_id = e.id
      WHERE s.status = 'completed' AND s.deleted_at_ms IS NULL AND s.performed_on BETWEEN ? AND ? GROUP BY e.muscle_group ORDER BY n DESC''',
          variables: [Variable(start), Variable(last)],
        )
        .get();
    final progression = await db
        .customSelect(
          '''SELECT c.name, c.muscle_group, s.performed_on AS day,
      MAX(COALESCE(w.weight_milli_lb, CAST(ROUND(w.weight_grams * 100000000.0 / 45359237) AS INTEGER))) AS load
      FROM workout_sessions s JOIN session_exercises e ON e.session_id = s.id JOIN workout_sets w ON w.exercise_id = e.id
      JOIN exercise_catalog c ON c.id = e.catalog_exercise_id WHERE s.status = 'completed' AND s.deleted_at_ms IS NULL AND s.performed_on BETWEEN ? AND ?
      GROUP BY c.id, s.performed_on ORDER BY s.performed_on''',
          variables: [Variable(start), Variable(last)],
        )
        .get();
    final progress = <String, List<ChartValue>>{};
    for (final r in progression) {
      final key =
          '${r.read<String>('name')} · ${r.read<String>('muscle_group')}';
      progress
          .putIfAbsent(key, () => [])
          .add(ChartValue(r.read<String>('day'), r.read<int>('load') / 1000));
    }
    final endExclusive = DateTime(
      end.year,
      end.month,
      end.day + 1,
    ).millisecondsSinceEpoch;
    final heartRows =
        (await db
                .customSelect(
                  'SELECT h.* FROM heart_samples h WHERE h.simulated = 0 AND h.measured_at_ms >= ? AND h.measured_at_ms < ? AND $visiblePulseSql ORDER BY h.measured_at_ms',
                  variables: [
                    Variable(first.millisecondsSinceEpoch),
                    Variable(endExclusive),
                  ],
                )
                .get())
            .map((r) => db.heartSamples.map(r.data))
            .toList();
    final heartDays = <String, List<int>>{};
    for (final row in heartRows) {
      final key = dateKey(
        DateTime.fromMillisecondsSinceEpoch(row.measuredAtMs),
      );
      heartDays.putIfAbsent(key, () => []).add(row.bpmMilli);
    }
    final heart = [
      for (final entry in heartDays.entries)
        ChartValue(
          entry.key,
          (entry.value.fold(0, (n, v) => n + v) ~/ entry.value.length) / 1000,
        ),
    ];
    final times = <String, double>{},
        runTimes = <String, double>{},
        volumes = <String, double>{};
    final workouts =
        await (db.select(db.workoutSessions)..where(
              (w) =>
                  w.status.equals('completed') &
                  w.deletedAtMs.isNull() &
                  w.performedOn.isBetweenValues(start, last),
            ))
            .get();
    for (final w in workouts) {
      times.update(
        w.performedOn,
        (v) => v + w.elapsedMs / 60000,
        ifAbsent: () => w.elapsedMs / 60000,
      );
    }
    for (final r in runs) {
      times.update(
        r.performedOn,
        (v) => v + r.elapsedMs / 60000,
        ifAbsent: () => r.elapsedMs / 60000,
      );
      runTimes.update(
        r.performedOn,
        (v) => v + r.elapsedMs / 60000,
        ifAbsent: () => r.elapsedMs / 60000,
      );
    }
    for (final row
        in await db
            .customSelect(
              'SELECT s.performed_on AS day, SUM(COALESCE(w.weight_milli_lb,ROUND(w.weight_grams*100000000.0/45359237))*w.repetitions)/1000.0 AS volume FROM workout_sessions s JOIN session_exercises e ON e.session_id=s.id JOIN workout_sets w ON w.exercise_id=e.id WHERE s.status=\'completed\' AND s.deleted_at_ms IS NULL AND s.performed_on BETWEEN ? AND ? GROUP BY s.performed_on',
              variables: [Variable(start), Variable(last)],
            )
            .get()) {
      volumes[row.read<String>('day')] = row.read<double>('volume');
    }
    final water = <String, double>{};
    for (final r in await (db.select(
      db.waterEntries,
    )..where((w) => w.performedOn.isBetweenValues(start, last))).get()) {
      water.update(
        r.performedOn,
        (v) => v + r.amountMl,
        ifAbsent: () => r.amountMl.toDouble(),
      );
    }
    final weight = <String, double>{}, waist = <String, double>{};
    for (final r
        in await (db.select(db.bodyMeasurements)
              ..where((w) => w.performedOn.isBetweenValues(start, last))
              ..orderBy([(w) => OrderingTerm.desc(w.createdAtMs)]))
            .get()) {
      if (r.weightGrams != null) {
        weight.putIfAbsent(r.performedOn, () => r.weightGrams! / 1000);
      }
      if (r.waistMm != null) {
        waist.putIfAbsent(r.performedOn, () => r.waistMm! / 10);
      }
    }
    for (final r
        in await (db.select(db.healthRecords)
              ..where((h) => h.kind.equals('weight'))
              ..orderBy([(h) => OrderingTerm.desc(h.startAtMs)]))
            .get()) {
      final day = dateKey(
        DateTime.fromMillisecondsSinceEpoch(
          r.startAtMs,
          isUtc: true,
        ).add(Duration(minutes: r.offsetMinutes)),
      );
      if (day.compareTo(start) >= 0 &&
          day.compareTo(last) <= 0 &&
          r.metricValue != null) {
        weight.putIfAbsent(day, () => r.metricValue! / 1000);
      }
    }
    final sleepRows = (await SleepRepository(db).load())
        .where(
          (s) =>
              s.wakeDay.compareTo(start) >= 0 && s.wakeDay.compareTo(last) <= 0,
        )
        .toList();
    final sleep = SleepSummary(sleepRows);
    final phases = <String, List<ChartValue>>{};
    for (final day in sleep.durationByDay.keys) {
      final night = SleepNightSummary(
        sleepRows.where((s) => s.wakeDay == day).toList(),
      );
      for (final p in [
        SleepPhase.awake,
        SleepPhase.rem,
        SleepPhase.light,
        SleepPhase.deep,
      ]) {
        final duration = night.phaseDuration(p);
        if (duration != null) {
          phases
              .putIfAbsent(p.label, () => [])
              .add(ChartValue(day, duration / 60000));
        }
      }
    }
    final macros = <String, Map<String, double>>{
      'protein': {},
      'carbs': {},
      'fat': {},
    };
    final missingMacros = <String, Set<String>>{
      for (final key in macros.keys) key: {},
    };
    for (final m in meals) {
      final portions = FoodPortion.decode(m.componentsJson);
      if (portions.isEmpty) {
        for (final key in macros.keys) {
          missingMacros[key]!.add(m.performedOn);
        }
        continue;
      }
      for (final key in macros.keys) {
        final values = portions
            .map(
              (p) => switch (key) {
                'protein' => p.proteinMilliG,
                'carbs' => p.carbsMilliG,
                _ => p.fatMilliG,
              },
            )
            .toList();
        if (values.any((v) => v == null)) {
          missingMacros[key]!.add(m.performedOn);
          continue;
        }
        final total =
            List.generate(
              portions.length,
              (i) => portions[i].scale(values[i]!),
            ).fold(0, (a, b) => a + b) /
            1000;
        macros[key]!.update(
          m.performedOn,
          (v) => v + total,
          ifAbsent: () => total,
        );
      }
    }
    for (final key in macros.keys) {
      for (final day in missingMacros[key]!) {
        macros[key]!.remove(day);
      }
    }
    List<ChartValue> fill(Map<String, double> map, {bool gaps = false}) => [
      for (var i = 0; i < period; i++)
        if (!gaps || map.containsKey(dateKey(first.add(Duration(days: i)))))
          ChartValue(
            dateKey(first.add(Duration(days: i))),
            map[dateKey(first.add(Duration(days: i)))] ?? 0,
          ),
    ];
    return Stats(
      sessions: sessionCount.read<int>('n'),
      sets: series.values.fold(0, (n, v) => n + v.toInt()),
      km: runMap.values.fold(0, (n, v) => n + v),
      kcal: mealMap.values.fold(0, (n, v) => n + v.toInt()),
      foodDays: mealMap.length,
      days: {
        'series': fill(series, gaps: true),
        'km': fill(runMap, gaps: true),
        'kcal': fill(mealMap, gaps: true),
        'time': fill(times, gaps: true),
        'runTime': fill(runTimes, gaps: true),
        'volume': fill(volumes, gaps: true),
        'water': fill(water, gaps: true),
        'weight': fill(weight, gaps: true),
        'waist': fill(waist, gaps: true),
        'sleep': sleep.chart,
        for (final e in macros.entries) e.key: fill(e.value, gaps: true),
      },
      groups: {
        for (final r in groupRows) r.read<String>('g'): r.read<int>('n'),
      },
      progress: progress,
      heart: heart,
      heartSampleCount: heartRows.length,
      sleepPhases: phases,
    );
  });
}
