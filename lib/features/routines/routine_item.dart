import '../../data/store/store.dart';
import '../../domain/doc.dart';

Doc itemFor(Doc e) {
  final last = store.lastSets('${e['id']}').firstOrNull, timed = e['tracking'] == 'time';
  return {
    'exercise_id': e['id'],
    'name': e['name'],
    'muscles': e['muscles'],
    'sets': 3,
    'reps': timed ? null : 10,
    'reps_max': null,
    'weight_lb': last?['weight_lb'],
    'seconds': timed ? 40 : null,
    'rest': 90,
    'note': '',
  };
}
