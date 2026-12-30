import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import 'session_exercise.dart';

/// The session going on. It lives in the database, so closing the app does not lose it.
class Session {
  Session(this.d);
  final Doc d;
  static Session? get current {
    final v = store.value<Map>('active');
    return v == null ? null : Session(Doc.from(v));
  }

  String get id => d['id'];
  String get name => d['name'];
  List<Doc> get items => (d['items'] as List).map((i) => Doc.from(i)).toList();

  /// Each exercise with what is already done of it.
  List<SessionExercise> get exercises {
    final all = items;
    return [
      for (final (i, item) in all.indexed)
        SessionExercise(id, item, counts: (set) => _placeOf(set, all) == i),
    ];
  }

  /// In which place of the routine each set was done: the same exercise may be in it twice.
  Doc get _places => Doc.from(d['places'] as Map? ?? const {});

  /// A set without a place goes to the first one with its exercise.
  int _placeOf(Doc set, List<Doc> all) {
    bool same(int i) => '${all[i]['exercise_id']}' == '${set['exercise_id']}';
    final place = _places['${set['id']}'] as int?;
    return place != null && place < all.length && same(place)
        ? place
        : [for (var i = 0; i < all.length; i++) i].indexWhere(same);
  }

  int get index => (d['index'] as int).clamp(0, items.isEmpty ? 0 : items.length - 1);
  bool get paused => d['paused_at'] != null;
  DateTime? get restUntil => d['rest_until'] == null ? null : DateTime.parse(d['rest_until']);

  /// Without the pauses.
  int get seconds =>
      (paused ? DateTime.parse(d['paused_at']) : DateTime.now())
          .difference(DateTime.parse(d['started']))
          .inSeconds -
      (d['paused'] as int);
  Future<void> save(Doc v) => store.set('active', {...d, ...v});
  Future<void> pause() => save({'paused_at': DateTime.now().toIso8601String(), 'rest_until': null});
  Future<void> resume() => save({
    'paused_at': null,
    'paused': d['paused'] + DateTime.now().difference(DateTime.parse(d['paused_at'])).inSeconds,
  });

  Future<void> finish({String notes = '', int? effort}) async {
    final w = store.get('workouts', id)!;
    await store.put('workouts', id, {
      ...w,
      'ended_at': stamp(DateTime.now()),
      'seconds': seconds,
      'notes': notes,
      'effort': effort,
    });
    await store.set('active', null);
  }

  Future<void> discard() async {
    await store.remove('workouts', id);
    await store.set('active', null);
  }

  /// The next exercise that still has sets left, going back to those skipped. Null if none has.
  int? _following(List<SessionExercise> all) =>
      [for (var i = 1; i < all.length; i++) (index + i) % all.length]
          .where((i) => !all[i].finished)
          .firstOrNull;

  Future<void> next() async {
    if (_following(exercises) case final to?) await save({'index': to});
  }

  Future<void> addRest(int seconds) =>
      save({'rest_until': restUntil!.add(Duration(seconds: seconds)).toIso8601String()});
  Future<void> skipRest() => save({'rest_until': null});

  Future<void> addExercise(Doc item) => save({
    'items': [...items, item],
    'index': items.length,
  });

  Future<void> replaceExercise(Doc exercise) => save({
    'items': [...items]
      ..[index] = {
        ...items[index],
        'exercise_id': exercise['id'],
        'name': exercise['name'],
        'muscles': exercise['muscles'],
        'weight_lb': null,
        // How the new one is done, which may not be how the other was.
        ...exercise['tracking'] == 'time'
            ? {'reps': null, 'reps_max': null, 'seconds': items[index]['seconds'] ?? 40}
            : {'reps': items[index]['reps'] ?? 10, 'seconds': null},
      },
  });

  /// Writes down a set of the current exercise. With its last one the next exercise comes in, with
  /// the rest still running.
  Future<SavedSet> record(SetValues values) async {
    final all = exercises, exercise = all[index], record = exercise.isRecord(values);
    // Counted before saving: what is done is read only once, and later it would include this set.
    final finished = exercise.done.length + 1 >= exercise.sets, following = _following(all);
    final set = newId(), places = {..._places, set: index};
    await save({'places': places});
    await store.put('sets', set, exercise.row(values, position: store.setsOf(id).length));
    await save({
      'places': places,
      'rest_until': exercise.rest > 0 && (following != null || !finished)
          ? DateTime.now().add(Duration(seconds: exercise.rest)).toIso8601String()
          : null,
      if (finished) 'index': ?following,
    });
    return SavedSet(record: record);
  }
}

/// What came of saving a set.
class SavedSet {
  const SavedSet({required this.record});

  /// It is the best one of that exercise so far.
  final bool record;
}
