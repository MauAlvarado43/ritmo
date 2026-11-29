import 'package:drift/drift.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/home/data/daily_summary_repository.dart';
import 'package:fitness_local_first/features/home/domain/daily_summary.dart';
import 'package:fitness_local_first/features/sleep/data/sleep_repository.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';

Future<Map<String, Object?>> wearDailyCatalog(AppDatabase db) async {
  final now = DateTime.now(), day = dateKey(DateTime.now());
  final summary = await DailySummaryRepository(db).load(day);
  final meals = await (db.select(
    db.mealEntries,
  )..where((m) => m.performedOn.equals(day) & m.status.equals('eaten'))).get();
  final water = await (db.select(
    db.waterEntries,
  )..where((w) => w.performedOn.equals(day))).get();
  final body =
      await (db.select(db.bodyMeasurements)..orderBy([
            (m) => OrderingTerm.desc(m.performedOn),
            (m) => OrderingTerm.desc(m.createdAtMs),
          ]))
          .get();
  final sleepRows = (await SleepRepository(
    db,
  ).load()).where((s) => s.wakeDay == day).toList();
  final sleep = SleepNightSummary(sleepRows);
  final menus = await db.select(db.mealMenus).get();
  final revisions = {
    for (final r in await db.select(db.wearReceipts).get()) r.id: r.revision,
  };
  int? macro(List<FoodPortion> parts, String key) {
    if (parts.isEmpty) return null;
    final values = parts
        .map(
          (p) => switch (key) {
            'proteinMilliG' => p.proteinMilliG,
            'carbsMilliG' => p.carbsMilliG,
            _ => p.fatMilliG,
          },
        )
        .toList();
    if (values.any((v) => v == null)) return null;
    return List.generate(
      parts.length,
      (i) => parts[i].scale(values[i]!),
    ).fold<int>(0, (a, b) => a + b);
  }

  return {
    'deletedActivities': [
      for (final w in await (db.select(
        db.workoutSessions,
      )..where((w) => w.deletedAtMs.isNotNull())).get())
        w.id,
      for (final r in await (db.select(
        db.runSessions,
      )..where((r) => r.deletedAtMs.isNotNull())).get())
        r.id,
    ],
    'foods': [
      for (final f in await db.select(db.foods).get())
        {
          'id': f.id,
          'name': f.name,
          'kcal': f.kcal,
          'serving': f.serving,
          'kind': 'food',
          'proteinMilliG': f.proteinMilliG,
          'carbsMilliG': f.carbsMilliG,
          'fatMilliG': f.fatMilliG,
        },
    ],
    'menus': [
      for (final m in menus)
        {
          'id': m.id,
          'name': m.name,
          'description': m.description,
          'kcal': m.kcal,
          'mealType': m.mealType,
          for (final k in ['proteinMilliG', 'carbsMilliG', 'fatMilliG'])
            k: macro(FoodPortion.decode(m.componentsJson), k),
        },
    ],
    'lastMeasures': {
      'weightGrams': body
          .where((m) => m.weightGrams != null)
          .firstOrNull
          ?.weightGrams,
      'waistMm': body.where((m) => m.waistMm != null).firstOrNull?.waistMm,
    },
    'summary': {
      'day': day,
      'checkedAtMs': now.millisecondsSinceEpoch,
      'activities': [
        for (final w in summary.workouts)
          {
            'id': w.id,
            'kind': 'workout',
            'revision': w.revision,
            'elapsedMs': w.elapsedMs,
            'timerStartedAtMs': w.timerStartedAtMs,
            'score': performanceScore([w]),
          },
        for (final r in summary.runs)
          {
            'id': r.id,
            'kind': 'run',
            'revision': revisions[r.id] ?? r.checkpointAtMs,
            'elapsedMs': r.elapsedMs,
            'timerStartedAtMs': r.timerStartedAtMs,
            'score': null,
          },
      ],
      'kcal': meals.fold(0, (n, m) => n + m.kcal),
      'mealIds': meals.map((m) => m.id).toList(),
      'waterMl': water.fold(0, (n, w) => n + w.amountMl),
      'waterIds': water.map((w) => w.id).toList(),
      'sleepMs': sleep.totalMs > 0 ? sleep.durationMs : null,
      'sleepHasStages': sleep.hasStages,
      'sleepComplete': sleep.complete,
      'sleepPhases': {
        for (final p in SleepPhase.values) p.name: sleep.phaseDuration(p),
      },
      'sleepAwakenings': sleep.awakenings,
    },
  };
}
