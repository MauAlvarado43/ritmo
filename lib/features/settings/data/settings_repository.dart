import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/features/settings/domain/personal_settings.dart';

class SettingsRepository {
  SettingsRepository(this.db, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() clock;
  PersonalSettings _map(PersonalPreferencesRecord? row) => row == null
      ? const PersonalSettings()
      : PersonalSettings(
          id: row.id,
          name: row.name,
          goal: row.goal,
          heightMm: row.heightMm,
          weeklyWorkouts: row.weeklyWorkouts,
          dailyKcal: row.dailyKcal,
          sleepTargetMinutes: row.sleepTargetMinutes,
          defaultFocus: row.defaultFocus,
          statsDays: row.statsDays,
        );
  Stream<PersonalSettings> watch() =>
      db.select(db.personalPreferences).watchSingleOrNull().map(_map);
  Future<PersonalSettings> load() async =>
      _map(await db.select(db.personalPreferences).getSingleOrNull());
  Future<void> save(PersonalSettings settings) async {
    settings.validate();
    await db.transaction(() async {
      final prior = await db.select(db.personalPreferences).getSingleOrNull();
      final time = max(prior?.updatedAtMs ?? 0, clock().millisecondsSinceEpoch);
      await db
          .into(db.personalPreferences)
          .insertOnConflictUpdate(
            PersonalPreferencesCompanion.insert(
              id: prior?.id ?? const Uuid().v4(),
              name: settings.name.trim(),
              goal: settings.goal.trim(),
              heightMm: Value(settings.heightMm),
              weeklyWorkouts: Value(settings.weeklyWorkouts),
              dailyKcal: Value(settings.dailyKcal),
              sleepTargetMinutes: Value(settings.sleepTargetMinutes),
              defaultFocus: settings.defaultFocus,
              statsDays: settings.statsDays,
              createdAtMs: prior?.createdAtMs ?? time,
              updatedAtMs: time,
            ),
          );
    });
  }
}
