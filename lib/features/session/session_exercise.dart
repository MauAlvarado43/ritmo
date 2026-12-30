import 'dart:math';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/strength.dart';
import 'set_values.dart';

export 'set_values.dart';

/// An exercise within the session: what the plan asks, what is done and what to lift now.
class SessionExercise {
  SessionExercise(this.sessionId, this.item, {this.counts});
  final String sessionId;

  /// Which sets of this exercise are of this place of the routine. Without it, all of them.
  final bool Function(Doc set)? counts;

  /// As it is in the routine.
  final Doc item;

  String get id => '${item['exercise_id']}';
  String get name => '${item['name']}';
  String get note => '${item['note'] ?? ''}';
  int get sets => item['sets'];
  int get rest => item['rest'] ?? 90;

  /// The one from the catalog, with its video and its muscles.
  late final Doc exercise = store.exercise(id) ?? item;
  late final List<Doc> done = [
    for (final s in store.setsOf(sessionId))
      if (s['exercise_id'] == id && (counts?.call(s) ?? true)) s,
  ];
  late final List<Doc> lastTime = store.lastSets(id, except: sessionId);

  bool get timed => exercise['tracking'] == 'time' || item['seconds'] != null;
  bool get usesBarbell => exercise['equipment'] == 'Barra' && !timed;
  bool get finished => done.length >= sets;
  double get progress => (done.length / sets).clamp(0, 1);

  /// How many rows the table has: the planned ones, and the extra ones if there are.
  int get rows => max(sets, done.length);

  /// What to propose: the same as the previous set, what was done last time or what the plan says.
  SetValues get proposal {
    final same = lastTime.isEmpty ? null : lastTime[done.length.clamp(0, lastTime.length - 1)];
    final from = done.isNotEmpty ? done.last : same;
    return SetValues(
      lb: from?['weight_lb'] ?? item['weight_lb'] ?? (usesBarbell ? 45 : null),
      reps: from?['reps'] ?? item['reps_max'] ?? item['reps'] ?? 10,
      seconds: from?['seconds'] ?? item['seconds'] ?? 40,
    );
  }

  /// Better than any set before, in this session or in others.
  bool isRecord(SetValues v) {
    final lb = v.lb, reps = v.reps, before = store.best(id, except: sessionId);
    if (timed || before == 0 || lb == null || lb <= 0 || reps == null) return false;
    final today = [
      for (final s in done)
        if (s['weight_lb'] != null) oneRep(s['weight_lb'], s['reps']),
    ];
    return oneRep(lb, reps) > [before, ...today].reduce(max);
  }

  /// The set as it is stored.
  Doc row(SetValues v, {required int position}) {
    final weighted = !timed && (exercise['tracking'] != 'reps' || (v.lb ?? 0) > 0);
    return {
      'workout_id': sessionId,
      'exercise_id': id,
      'exercise_name': name,
      'muscles': item['muscles'] ?? exercise['muscles'],
      'position': position,
      'reps': timed ? null : v.reps,
      'weight_lb': weighted ? v.lb : null,
      'seconds': timed ? v.seconds : null,
      'done_at': stamp(DateTime.now()),
    };
  }
}
