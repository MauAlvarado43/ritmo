import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';

String pace(Doc r) {
  final km = (r['meters'] as num) / 1000;
  return km < .05 ? 'Sin ritmo' : '${stopwatch((r['seconds'] / km).round())} /km';
}

/// A run with the phone's GPS. It goes on with the screen off, with a notification while it lasts.
class Running extends ChangeNotifier {
  static final Running it = Running();
  final List<List<num>> route = [];
  final Stopwatch watch = Stopwatch();
  DateTime? started;
  double meters = 0;
  StreamSubscription<Position>? _gps;
  Position? _last;
  bool get on => started != null;

  Future<String?> start() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return 'Enciende la ubicación del celular para medir la distancia.';
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
      return 'Permite la ubicación en los ajustes del celular para medir la distancia.';
    }
    route.clear();
    meters = 0;
    _last = null;
    started = DateTime.now();
    watch
      ..reset()
      ..start();
    _listen();
    notifyListeners();
    return null;
  }

  void _listen() => _gps = Geolocator.getPositionStream(
    locationSettings: AndroidSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 4,
      intervalDuration: const Duration(seconds: 2),
      foregroundNotificationConfig: const ForegroundNotificationConfig(
        notificationTitle: 'Carrera en curso',
        notificationText: 'Midiendo tu distancia',
        enableWakeLock: true,
      ),
    ),
  ).listen(add, onError: (_) {});

  void add(Position p) {
    // Imprecise points and impossible jumps would add distance nobody ran.
    if (!watch.isRunning || p.accuracy > 30) return;
    final l = _last;
    if (l != null) {
      final d = Geolocator.distanceBetween(l.latitude, l.longitude, p.latitude, p.longitude),
          s = max(1, p.timestamp.difference(l.timestamp).inSeconds);
      if (d / s > 12) return;
      meters += d;
    }
    _last = p;
    route.add([
      double.parse(p.latitude.toStringAsFixed(6)),
      double.parse(p.longitude.toStringAsFixed(6)),
      watch.elapsed.inSeconds,
    ]);
    notifyListeners();
  }

  void pause() {
    watch.stop();
    _gps?.cancel();
    _last = null;
    notifyListeners();
  }

  void resume() {
    watch.start();
    _listen();
    notifyListeners();
  }

  Future<Doc?> finish({bool keep = true}) async {
    await _gps?.cancel();
    watch.stop();
    final id = newId(),
        r = {
          'started_at': stamp(started!),
          'seconds': max(1, watch.elapsed.inSeconds),
          'meters': double.parse(meters.toStringAsFixed(1)),
          'source': 'phone',
          'route': List.of(route),
        };
    started = null;
    if (keep) await store.put('runs', id, r);
    notifyListeners();
    return keep ? store.get('runs', id) : null;
  }
}
