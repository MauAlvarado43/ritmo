import 'dart:math';

import '../core/format.dart';
import 'doc.dart';

/// What one could lift once, estimated from a set (Epley). Past twelve reps it says little.
double oneRep(num lb, int reps) => reps <= 1 ? lb.toDouble() : lb * (1 + min(reps, 12) / 30);

double volume(Iterable<Doc> sets) =>
    sets.fold(0, (a, s) => a + (s['weight_lb'] as num? ?? 0) * (s['reps'] as num? ?? 0));

class Lift {
  Lift(this.id, this.name);
  final String id, name;
  final Map<String, double> days = {};
  int count = 0;
  List<(DateTime, double)> get points =>
      (days.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
          .map((e) => (parseDay(e.key), e.value))
          .toList();
  double get gain => points.length < 2 ? 0 : points.last.$2 - points.first.$2;
}

/// For each exercise with weight, its best set of each day. The ones trained the most go first.
List<Lift> strength(Iterable<Doc> sets) {
  final all = <String, Lift>{};
  for (final s in sets) {
    final lb = s['weight_lb'] as num?, reps = s['reps'] as int?;
    if (lb == null || lb == 0 || reps == null || reps == 0) continue;
    final id = '${s['exercise_id'] ?? s['exercise_name']}',
        l = all.putIfAbsent(id, () => Lift(id, s['exercise_name'])),
        day = iso(at(s['done_at']));
    l.count++;
    l.days[day] = max(l.days[day] ?? 0, oneRep(lb, reps));
  }
  return all.values.where((l) => l.days.length > 1).toList()
    ..sort((a, b) => b.count.compareTo(a.count));
}

/// «4 × 10, 90 lb»
String goalText(Doc i) {
  final reps = i['reps'], top = i['reps_max'], secs = i['seconds'], lb = i['weight_lb'] as num?;
  return '${i['sets']} × ${secs != null
      ? '$secs s'
      : top != null
      ? '$reps a $top'
      : reps ?? 'al fallo'}${lb != null && lb > 0 ? ', ${trim(lb)} lb' : ''}';
}

/// A set in few characters: «90 × 10», «12 reps», «45 s».
String setText(Doc s) => s['seconds'] != null && s['reps'] == null
    ? '${s['seconds']} s'
    : s['weight_lb'] == null
    ? '${s['reps']} reps'
    : '${trim(s['weight_lb'])} × ${s['reps']}';
