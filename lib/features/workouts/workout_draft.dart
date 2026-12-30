import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../routines/routine_item.dart';

/// An exercise being written down, with its sets.
class DraftExercise {
  DraftExercise(this.exercise, this.sets);
  final Doc exercise;
  final List<Doc> sets;

  String get name => '${exercise['name']}';
  bool get timed =>
      exercise['tracking'] == 'time' || sets.any((s) => s['seconds'] != null && s['reps'] == null);

  /// One more set, the same as the last one.
  void addSet() => sets.add({
    for (final k in ['reps', 'weight_lb', 'seconds']) k: sets.last[k],
  });
}

/// A session that is written down after the fact, or one that is being corrected.
class WorkoutDraft {
  WorkoutDraft([this.of])
    : when = of == null ? DateTime.now().subtract(const Duration(hours: 1)) : at(of['started_at']),
      minutes = of == null ? 60 : ((of['seconds'] as num) / 60).round().clamp(1, 600),
      name = of?['name'] ?? 'Entrenamiento',
      routine = of?['routine_id'] {
    for (final s in of == null ? const <Doc>[] : store.setsOf(of!['id'])) {
      _before.add('${s['id']}');
      if (exercises.lastOrNull?.exercise['id'] != s['exercise_id']) {
        exercises.add(DraftExercise(_exerciseOf(s), []));
      }
      exercises.last.sets.add({...s});
    }
  }

  /// The one that is being corrected.
  final Doc? of;
  DateTime when;
  int minutes;
  String name;
  String? routine;
  final List<DraftExercise> exercises = [];
  final Set<String> _before = {};

  static Doc _exerciseOf(Doc set) =>
      store.exercise(set['exercise_id']) ??
      {'id': set['exercise_id'], 'name': set['exercise_name'], 'muscles': set['muscles']};

  /// Fills it with what a routine asks, with the weights of the last time.
  void useRoutine(Doc r) {
    routine = r['id'];
    name = r['name'];
    exercises
      ..clear()
      ..addAll([for (final i in r['items'] as List) _planned(Doc.from(i))]);
  }

  static DraftExercise _planned(Doc item) {
    final id = '${item['exercise_id']}', timed = item['seconds'] != null;
    return DraftExercise(store.exercise(id) ?? {...item, 'id': id}, [
      for (var n = 0; n < (item['sets'] as int); n++)
        {
          'reps': timed ? null : item['reps_max'] ?? item['reps'] ?? 10,
          'weight_lb': store.lastSets(id).firstOrNull?['weight_lb'] ?? item['weight_lb'],
          'seconds': item['seconds'],
        },
    ]);
  }

  void add(Doc exercise) {
    final item = itemFor(exercise);
    exercises.add(
      DraftExercise(exercise, [
        {'reps': item['reps'], 'weight_lb': item['weight_lb'], 'seconds': item['seconds']},
      ]),
    );
  }

  /// Why it cannot be saved yet.
  String? get problem => exercises.every((e) => e.sets.isEmpty)
      ? 'Agrega al menos una serie.'
      : when.isAfter(DateTime.now())
      ? 'Esa hora todavía no llega.'
      : null;

  Future<void> save() async {
    final id = '${of?['id'] ?? newId()}', length = Duration(minutes: minutes);
    await store.put('workouts', id, {
      ...?of,
      'routine_id': routine,
      'name': name,
      'started_at': stamp(when),
      'ended_at': stamp(when.add(length)),
      'seconds': length.inSeconds,
      'source': of?['source'] ?? 'manual',
      'notes': of?['notes'] ?? '',
    }, quiet: true);
    final kept = await _saveSets(id, length);
    for (final gone in _before.difference(kept)) {
      await store.remove('sets', gone);
    }
    store.touch();
  }

  Future<Set<String>> _saveSets(String workout, Duration length) async {
    final all = [
      for (final e in exercises)
        for (final s in e.sets) (e.exercise, s),
    ];
    final kept = <String>{};
    for (final (n, (exercise, set)) in all.indexed) {
      final id = '${set['id'] ?? newId()}';
      kept.add(id);
      await store.put('sets', id, {
        ...set,
        'workout_id': workout,
        'exercise_id': exercise['id'],
        'exercise_name': exercise['name'],
        'muscles': exercise['muscles'],
        'position': n,
        // Spread along the session, so the order is the one on screen.
        'done_at': stamp(
          when.add(Duration(seconds: length.inSeconds * (n + 1) ~/ (all.length + 1))),
        ),
      }, quiet: true);
    }
    return kept;
  }
}
