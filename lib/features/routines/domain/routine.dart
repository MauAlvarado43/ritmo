import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/validation.dart';
import 'package:fitness_local_first/domain/workout.dart';

class RoutineExercise {
  const RoutineExercise({
    this.id,
    required this.name,
    required this.group,
    this.sets = 3,
    this.reps = 10,
    this.milliLb = 0,
  });
  final String? id;
  final String name, group;
  final int sets, reps, milliLb;
  void validate() {
    validateName(name, 'El ejercicio');
    if (!muscleGroups.contains(group) ||
        sets < 1 ||
        sets > 50 ||
        reps < 1 ||
        reps > 1000 ||
        milliLb < 0 ||
        milliLb > 4400000) {
      throw const AppFailure(
        'Revisa el grupo muscular, las series, las repeticiones y la carga.',
      );
    }
  }
}

class TrainingRoutine {
  const TrainingRoutine({
    required this.id,
    required this.name,
    required this.exercises,
  });
  final String id, name;
  final List<RoutineExercise> exercises;
  String get focus => exercises.map((e) => e.group).toSet().join(' + ');
}
