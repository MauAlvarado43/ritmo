part of 'store.dart';

/// What the screens ask: who one is, what to train, and what was logged.
mixin StoreQueries on StoreBase {
  Doc get me => _kv['me'] ?? const {};
  Doc get user => me['user'] ?? const {};
  Doc? get gym => me['gym'];
  Doc? get coach => me['coach'];
  List get roles => me['roles'] ?? const [];
  bool get isCoach => roles.contains('coach');

  /// How the app is being used: training, or as a coach. Whoever is both switches from their profile.
  bool get asCoach => !Config.local && isCoach && (value<String>('mode') ?? 'coach') == 'coach';
  Doc get goals => {
    'weekly_workouts': 4,
    'kcal': 2200,
    'protein': 130,
    'carbs': 250,
    'fat': 70,
    'water_ml': 2500,
    'sleep_min': 480,
    'steps': 8000,
    ...?(me['goals'] as Map?),
  };
  String get myId => user['id'] ?? 'me';
  bool get signedIn => Config.local || (api.signedIn && me.isNotEmpty);

  /// Any exercise by its id, wherever it comes from.
  Doc? exercise(String? id) => _general[id] ?? get('exercises', id);
  List<Doc> get exercises => [
    ..._of('exercises').where((e) => e['archived'] != true).toList()
      ..sort((a, b) => plain(a['name']).compareTo(plain(b['name']))),
    ...catalog,
  ];

  List<Doc> get myRoutines =>
      _of('routines').where((r) => r['member_id'] == myId).toList()
        ..sort((a, b) => _firstDay(a).compareTo(_firstDay(b)));
  static int _firstDay(Doc r) => (r['days'] as List).isEmpty ? 9 : (r['days'] as List).first;

  /// Those of the gym and of the coach, which one can copy.
  List<Doc> get templates =>
      _of('routines').where((r) => r['member_id'] == null).toList()
        ..sort((a, b) => plain(a['name']).compareTo(plain(b['name'])));
  Doc? get myDiet {
    final mine = _of('diets').where((d) => d['member_id'] == myId).toList()
      ..sort((a, b) => '${b['updated_at']}'.compareTo('${a['updated_at']}'));
    return mine.firstOrNull;
  }

  /// The one for today; if none is, the next one coming.
  Doc? routineFor(DateTime day) {
    final mine = myRoutines.where((r) => (r['items'] as List).isNotEmpty).toList();
    for (var i = 0; i < 7; i++) {
      final d = (day.weekday - 1 + i) % 7,
          r = mine.where((r) => (r['days'] as List).contains(d)).firstOrNull;
      if (r != null) return r;
    }
    // Without fixed days, the one that has waited the longest.
    final last = {for (final w in workouts.reversed) w['routine_id']: '${w['started_at']}'};
    return (mine..sort((a, b) => (last[a['id']] ?? '').compareTo(last[b['id']] ?? ''))).firstOrNull;
  }

  List<Doc> get workouts =>
      _of('workouts').where((w) => w['ended_at'] != null).toList()
        ..sort((a, b) => '${b['started_at']}'.compareTo('${a['started_at']}'));

  /// The sets of the last session that had this exercise, to suggest weights.
  List<Doc> lastSets(String exercise, {String? except}) {
    final all = _of('sets')
        .where((s) => s['exercise_id'] == exercise && s['workout_id'] != except)
        .toList();
    if (all.isEmpty) return const [];
    all.sort((a, b) => '${b['done_at']}'.compareTo('${a['done_at']}'));
    return all.where((s) => s['workout_id'] == all.first['workout_id']).toList().reversed.toList();
  }

  /// The best estimate before a session, to know when a set breaks it.
  double best(String exercise, {String? except}) => _of('sets')
      .where(
        (s) =>
            s['exercise_id'] == exercise &&
            s['workout_id'] != except &&
            s['weight_lb'] != null &&
            (s['reps'] ?? 0) > 0,
      )
      .fold(0.0, (a, s) {
        final v = oneRep(s['weight_lb'], s['reps']);
        return v > a ? v : a;
      });
  Set<String> get trainedDays => {
    for (final w in _of('workouts'))
      if (w['ended_at'] != null) iso(at(w['started_at'])),
    for (final r in _of('runs')) iso(at(r['started_at'])),
  };

  List<Doc> mealsOn(DateTime d) =>
      _of('meals').where((m) => m['day'] == iso(d)).toList()
        ..sort((a, b) => '${a['time']}'.compareTo('${b['time']}'));
  int waterOn(DateTime d) =>
      _of('water').where((m) => m['day'] == iso(d)).fold(0, (a, w) => a + (w['ml'] as num).toInt());
  int? stepsOn(DateTime d) =>
      (_of('steps').where((s) => s['day'] == iso(d)).firstOrNull?['steps'] as num?)?.toInt();
  List<Doc> get nights =>
      _of('sleep').toList()..sort((a, b) => '${b['ended_at']}'.compareTo('${a['ended_at']}'));
  List<(DateTime, double)> series(String part) =>
      (_of('measurements')
          .where((m) => m[part] != null)
          .map((m) => (parseDay(m['day']), (m[part] as num).toDouble()))
          .toList()
        ..sort((a, b) => a.$1.compareTo(b.$1)));
  double? latest(String part) => series(part).lastOrNull?.$2;
}
