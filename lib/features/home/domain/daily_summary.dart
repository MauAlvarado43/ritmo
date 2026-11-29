import 'dart:math';

import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/data/app_database.dart';

/// Planned repetitions only. Extra sets never inflate performance.
int? performanceScore(List<Workout> workouts) {
  final scores = <double>[];
  for (final w in workouts) {
    var planned = 0, performed = 0;
    for (final e in w.exercises) {
      if (e.targetSets == null || e.targetReps == null) continue;
      planned += e.targetSets! * e.targetReps!;
      for (final s in e.sets.take(e.targetSets!)) {
        performed += min(s.repetitions, e.targetReps!);
      }
    }
    if (planned > 0) scores.add(performed / planned);
  }
  return scores.isEmpty
      ? null
      : (100 * scores.reduce((a, b) => a + b) / scores.length).round();
}

class DailySummary {
  const DailySummary(this.workouts, this.runs);
  final List<Workout> workouts;
  final List<RunSession> runs;
  int get activityCount => workouts.length + runs.length;
  int? get score => performanceScore(workouts);
  int elapsedAt(int ms) =>
      workouts.fold(0, (n, w) => n + w.elapsedAt(ms)) +
      runs.fold(
        0,
        (n, r) =>
            n +
            r.elapsedMs +
            (r.timerStartedAtMs == null
                ? 0
                : (ms - r.timerStartedAtMs!).clamp(0, 31536000000)),
      );
}
