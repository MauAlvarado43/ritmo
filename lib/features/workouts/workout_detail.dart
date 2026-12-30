import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/strength.dart';

/// A finished session with its sets, ready to show.
class WorkoutDetail {
  const WorkoutDetail(this.workout, this.sets, {this.mine = true});
  final Doc workout;
  final List<Doc> sets;

  /// False when a coach looks at the one of a student.
  final bool mine;

  String get id => '${workout['id']}';
  int get seconds => (workout['seconds'] as num? ?? 0).toInt();
  String get notes => '${workout['notes'] ?? ''}';
  DateTime get start => at(workout['started_at']);

  /// Pairs of second and beats, every so often.
  List get heartRate => workout['hr'] as List? ?? const [];

  /// The sets of each exercise, by its name.
  Map<String, List<Doc>> get byExercise {
    final groups = <String, List<Doc>>{};
    for (final s in sets) {
      (groups['${s['exercise_name']}'] ??= []).add(s);
    }
    return groups;
  }

  /// The best set of each exercise that beat everything done before that day.
  List<String> get records => [
    if (mine)
      for (final MapEntry(key: name, value: group) in byExercise.entries)
        if (_record(group) case final best?)
          '$name: ${trim(best['weight_lb'])} lb × ${best['reps']}',
  ];

  Doc? _record(List<Doc> group) {
    final exercise = group.first['exercise_id'];
    if (exercise == null) return null;
    final started = '${workout['started_at']}';
    final before = _best(
      store
          .list('sets')
          .where((s) => s['exercise_id'] == exercise && '${s['done_at']}'.compareTo(started) < 0),
    );
    final top = _best(group);
    return before != null && top != null && _strength(top) > _strength(before) ? top : null;
  }

  static double _strength(Doc s) => oneRep(s['weight_lb'], s['reps']);

  static Doc? _best(Iterable<Doc> sets) => sets
      .where((s) => (s['weight_lb'] as num? ?? 0) > 0 && s['reps'] != null)
      .fold(null, (best, s) => best == null || _strength(s) > _strength(best) ? s : best);
}
