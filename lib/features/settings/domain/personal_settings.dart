import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/workout.dart';

class PersonalSettings {
  const PersonalSettings({
    this.id,
    this.name = '',
    this.goal = '',
    this.heightMm,
    this.weeklyWorkouts,
    this.dailyKcal,
    this.sleepTargetMinutes,
    this.defaultFocus = 'General',
    this.statsDays = 30,
  });
  final String? id;
  final String name, goal, defaultFocus;
  final int? heightMm, weeklyWorkouts, dailyKcal, sleepTargetMinutes;
  final int statsDays;
  void validate() {
    if (name.trim().length > 100 || goal.trim().length > 500) {
      throw const AppFailure('El nombre o el objetivo es demasiado largo.');
    }
    for (final field in [
      (heightMm, 500, 3000, 'Altura'),
      (weeklyWorkouts, 1, 14, 'Entrenamientos por semana'),
      (dailyKcal, 1, 20000, 'Meta de kcal'),
      (sleepTargetMinutes, 60, 1440, 'Meta de sueño'),
    ]) {
      if (field.$1 != null && (field.$1! < field.$2 || field.$1! > field.$3)) {
        throw AppFailure('${field.$4}: valor fuera del rango permitido.');
      }
    }
    if (![7, 30, 90].contains(statsDays) ||
        !muscleGroups.contains(defaultFocus)) {
      throw const AppFailure('Preferencia inválida.');
    }
  }
}
