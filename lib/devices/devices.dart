import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../core/config.dart';
import '../core/format.dart';
import '../data/store/store.dart';
import '../domain/doc.dart';

/// The watch and Android's Health Connect. The native side is in android/app/src/main/kotlin.
class Devices extends ChangeNotifier {
  static const _watch = MethodChannel('magnesia/watch'), _health = MethodChannel('magnesia/health');

  /// null until it is known.
  bool? watchNearby;
  bool healthAvailable = false, reading = false;
  Set<String> healthGranted = {};
  Timer? _push;
  String _sent = '';

  void start() {
    _watch.setMethodCallHandler((c) async {
      if (c.method == 'arrived') await _collect();
    });
    store.addListener(_changed);
    refresh();
  }

  Future<void> refresh() async {
    await _collect();
    await checkHealth();
    if (healthGranted.isNotEmpty) await readHealth();
    _changed();
  }

  // ---------------------------------------------------------------- watch

  /// What the watch needs to work on its own at the gym: the routines, the last weights and the gym's color.
  Doc watchState() => {
    'v': 1,
    'name': store.gym?['name'] ?? Config.name,
    'color': store.gym?['color'] ?? store.value<String>('color') ?? '#1F5FBF',
    'today': store.routineFor(DateTime.now())?['id'],
    'signed_in': store.signedIn,
    'routines': [
      for (final r in store.myRoutines)
        {
          'id': r['id'],
          'name': r['name'],
          'days': r['days'],
          'items': [
            for (final i in r['items'])
              {
                'id': i['exercise_id'],
                'name': i['name'],
                'muscles': i['muscles'],
                'sets': i['sets'],
                'rest': i['rest'],
                'reps': _last(i)?['reps'] ?? i['reps_max'] ?? i['reps'],
                'lb': _last(i)?['weight_lb'] ?? i['weight_lb'],
                'seconds': i['seconds'],
              },
          ],
        },
    ],
  };
  Doc? _last(Map i) => store.lastSets('${i['exercise_id']}').firstOrNull;

  void _changed() {
    _push?.cancel();
    _push = Timer(const Duration(milliseconds: 1500), () async {
      if (!store.ready) return;
      final state = jsonEncode(watchState());
      if (state == _sent) return;
      try {
        watchNearby = await _watch.invokeMethod<bool>('send', state) ?? false;
        _sent = state;
        notifyListeners();
      } on PlatformException {
        watchNearby = false;
      } on MissingPluginException {
        watchNearby = false;
      }
    });
  }

  bool _collecting = false;

  /// Brings the sessions the watch finished. They are only taken off the watch once they are saved here.
  Future<void> _collect() async {
    if (_collecting || !store.ready || !store.signedIn) return;
    _collecting = true;
    try {
      final items = await _watch.invokeListMethod<Map>('collect') ?? [];
      for (final item in items) {
        final Map data = jsonDecode('${item['data']}');
        for (final c in data['changes'] as List) {
          await store.put('${c['kind']}', '${c['id']}', Doc.from(c['data']), quiet: true);
        }
        await _watch.invokeMethod('done', item['uri']);
      }
      if (items.isNotEmpty) await store.set('watch_at', stamp(DateTime.now()));
    } on PlatformException {
      // No watch, or without Google's services.
    } on MissingPluginException {
      // Tests.
    } finally {
      _collecting = false;
    }
  }

  // ---------------------------------------------------------------- Health Connect

  Future<void> checkHealth() async {
    try {
      final s = await _health.invokeMapMethod<String, dynamic>('status');
      healthAvailable = s?['available'] == true;
      healthGranted = {...(s?['granted'] as List? ?? []).cast<String>()};
    } on PlatformException {
      healthAvailable = false;
    } on MissingPluginException {
      healthAvailable = false;
    }
    notifyListeners();
  }

  Future<void> askHealth() async {
    final granted = await _health.invokeListMethod<String>('ask') ?? [];
    healthGranted = granted.toSet();
    notifyListeners();
    if (granted.isNotEmpty) await readHealth();
  }

  Future<void> openHealth() => _health.invokeMethod('open');

  static String idOf(String kind, String key) =>
      const Uuid().v5(Namespace.url.value, '${store.myId}:$kind:$key');

  /// Removes something that Health Connect may still have, and does not bring it again.
  Future<void> forget(String kind, String id) async {
    await store.set('health_removed', {...?store.value<List>('health_removed'), id}.toList());
    await store.remove(kind, id);
  }

  /// Brings sleep, steps and weight of the last thirty days. Each record keeps the same id every time it is read,
  /// so reading again does not repeat anything.
  Future<void> readHealth() async {
    if (reading) return;
    reading = true;
    notifyListeners();
    final removed = {...?store.value<List>('health_removed')};
    Future<void> keep(String kind, String key, Doc data) async {
      final id = idOf(kind, key), old = store.get(kind, id);
      // What was removed or corrected by hand stays that way.
      if (removed.contains(id) || old?['source'] == 'manual') return;
      if (old == null || data.entries.any((e) => jsonEncode(old[e.key]) != jsonEncode(e.value))) {
        await store.put(kind, id, data, quiet: true);
      }
    }

    try {
      final r = await _health.invokeMapMethod<String, dynamic>('read', 30) ?? {};
      for (final n in r['sleep'] as List? ?? []) {
        await keep('sleep', '${n['id']}', {
          'started_at': stamp(DateTime.fromMillisecondsSinceEpoch(n['start'])),
          'ended_at': stamp(DateTime.fromMillisecondsSinceEpoch(n['end'])),
          'stages': [
            for (final s in n['stages']) [s[0], s[1]],
          ],
          'source': 'health',
        });
      }
      for (final d in r['steps'] as List? ?? []) {
        await keep('steps', '${d['day']}', {'day': d['day'], 'steps': d['steps']});
      }
      for (final w in r['weight'] as List? ?? []) {
        // What was written by hand that day stays.
        if (store
            .list('measurements')
            .any(
              (m) => m['day'] == w['day'] && m['source'] != 'health' && m['weight_kg'] != null,
            )) {
          continue;
        }
        await keep('measurements', 'weight:${w['day']}', {
          'day': w['day'],
          'weight_kg': double.parse((w['kg'] as num).toStringAsFixed(1)),
          'source': 'health',
        });
      }
      await store.set('health_at', stamp(DateTime.now()));
    } on PlatformException {
      // Permissions were taken away; the next check notices.
    } finally {
      reading = false;
      notifyListeners();
    }
  }
}

final devices = Devices();
