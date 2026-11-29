import 'package:fitness_local_first/domain/weights.dart';

class RecordedSet {
  const RecordedSet({
    required this.id,
    required this.position,
    required this.repetitions,
    required this.weightGrams,
    required this.recordedAtMs,
    this.weightMilliLb,
  });
  final String id;
  final int position;
  final int repetitions;
  final int weightGrams;
  final int recordedAtMs;
  final int? weightMilliLb;
  int get loadMilliLb => weightMilliLb ?? gramsToMilliLb(weightGrams);

  Map<String, Object> toJson() => {
    'id': id,
    'position': position,
    'repetitions': repetitions,
    'weightGrams': weightGrams,
    'recordedAtMs': recordedAtMs,
    'weightMilliLb': loadMilliLb,
  };
}

class RecordedExercise {
  RecordedExercise({
    required this.id,
    required this.name,
    required this.position,
    required this.createdAtMs,
    required List<RecordedSet> sets,
    this.muscleGroup = 'General',
    this.catalogExerciseId,
    this.targetSets,
    this.targetReps,
    this.defaultMilliLb,
  }) : sets = List.unmodifiable(sets);
  final String id;
  final String name;
  final int position;
  final int createdAtMs;
  final List<RecordedSet> sets;
  final String muscleGroup;
  final String? catalogExerciseId;
  final int? targetSets, targetReps, defaultMilliLb;

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'position': position,
    'createdAtMs': createdAtMs,
    'muscleGroup': muscleGroup,
    'catalogExerciseId': ?catalogExerciseId,
    'targetSets': ?targetSets,
    'targetReps': ?targetReps,
    'defaultMilliLb': ?defaultMilliLb,
    'sets': sets.map((s) => s.toJson()).toList(),
  };
}

class Workout {
  Workout({
    required this.id,
    required this.title,
    required this.status,
    required this.startedAtMs,
    required this.startedOffsetMinutes,
    required this.completedAtMs,
    required this.createdAtMs,
    required this.updatedAtMs,
    required this.revision,
    required this.originDeviceId,
    required List<RecordedExercise> exercises,
    this.performedOn = '',
    this.focus = 'General',
    this.elapsedMs = 0,
    this.timerStartedAtMs,
    this.deletedAtMs,
    this.routineId,
  }) : exercises = List.unmodifiable(exercises);
  final String id;
  final String title;
  final String status;
  final int startedAtMs;
  final int startedOffsetMinutes;
  final int? completedAtMs;
  final int createdAtMs;
  final int updatedAtMs;
  final int revision;
  final String originDeviceId;
  final List<RecordedExercise> exercises;
  final String performedOn;
  final String focus;
  final int elapsedMs;
  final int? timerStartedAtMs;
  final int? deletedAtMs;
  final String? routineId;
  int elapsedAt(int nowMs) =>
      elapsedMs +
      (timerStartedAtMs == null
          ? 0
          : (nowMs - timerStartedAtMs!).clamp(0, 31536000000));
  int get volumeMilliLb => exercises.fold(
    0,
    (n, e) => n + e.sets.fold(0, (v, s) => v + s.repetitions * s.loadMilliLb),
  );
  bool get isCompleted => status == 'completed' || deletedAtMs != null;
  int get setCount => exercises.fold(0, (n, e) => n + e.sets.length);
  int get volumeGrams => exercises.fold(
    0,
    (n, e) => n + e.sets.fold(0, (v, s) => v + s.repetitions * s.weightGrams),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'status': status,
    'startedAtMs': startedAtMs,
    'startedOffsetMinutes': startedOffsetMinutes,
    'completedAtMs': completedAtMs,
    'createdAtMs': createdAtMs,
    'updatedAtMs': updatedAtMs,
    'revision': revision,
    'originDeviceId': originDeviceId,
    'performedOn': performedOn,
    'focus': focus,
    'elapsedMs': elapsedMs,
    'timerStartedAtMs': timerStartedAtMs,
    'deletedAtMs': deletedAtMs,
    'routineId': routineId,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };
}

class WorkoutSummary {
  const WorkoutSummary({
    required this.id,
    required this.title,
    required this.startedAtMs,
    required this.exerciseCount,
    required this.setCount,
    required this.volumeGrams,
    this.performedOn = '',
    this.focus = 'General',
    this.elapsedMs = 0,
    this.volumeMilliLb = 0,
  });
  final String id;
  final String title;
  final int startedAtMs;
  final int exerciseCount;
  final int setCount;
  final int volumeGrams;
  final String performedOn;
  final String focus;
  final int elapsedMs;
  final int volumeMilliLb;
}

const muscleGroups = [
  'General',
  'Pecho',
  'Espalda',
  'Lumbar',
  'Trapecio',
  'Hombros',
  'Bíceps',
  'Tríceps',
  'Antebrazo',
  'Piernas',
  'Cuádriceps',
  'Isquiotibiales',
  'Aductores',
  'Abductores',
  'Pantorrillas',
  'Glúteos',
  'Abdomen',
  'Cuerpo completo',
];
String normalizedExercise(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
