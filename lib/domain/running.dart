import 'dart:math';

import 'package:fitness_local_first/domain/failures.dart';

class GpsFix {
  const GpsFix(this.latitude, this.longitude, this.accuracy, this.atMs);
  final double latitude, longitude, accuracy;
  final int atMs;
  bool get valid =>
      latitude.isFinite &&
      longitude.isFinite &&
      accuracy.isFinite &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180 &&
      accuracy >= 0 &&
      accuracy <= 35;
}

double gpsDistance(GpsFix a, GpsFix b) {
  double rad(double d) => d * pi / 180;
  final lat = rad(b.latitude - a.latitude),
      lon = rad(b.longitude - a.longitude);
  final h =
      pow(sin(lat / 2), 2) +
      cos(rad(a.latitude)) * cos(rad(b.latitude)) * pow(sin(lon / 2), 2);
  return 6371000 * 2 * asin(sqrt(h.clamp(0, 1)));
}

/// null = ignored noise/outlier; 0 = new segment anchor (first fix/long gap).
int? acceptedGpsDelta(GpsFix? previous, GpsFix next) {
  if (!next.valid) return null;
  if (previous == null) return 0;
  final gap = next.atMs - previous.atMs;
  if (gap <= 0) return null;
  if (gap > 60000) return 0;
  final distance = gpsDistance(previous, next);
  if (distance / (gap / 1000) > 15) return null;
  if (distance < max(5, max(previous.accuracy, next.accuracy))) return null;
  return (distance * 1000).round();
}

int parseDistanceMm(String input) {
  final value = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,4}(\.\d{1,3})?$').hasMatch(value)) {
    throw const AppFailure('Ingresa km con hasta 3 decimales.');
  }
  final p = value.split('.');
  final result =
      int.parse(p[0]) * 1000000 +
      (p.length == 2 ? int.parse(p[1].padRight(3, '0')) * 1000 : 0);
  if (result <= 0 || result > 1000000000) {
    throw const AppFailure('Ingresa una distancia entre 0,001 y 1000 km.');
  }
  return result;
}

String kmLabel(int mm) =>
    (mm / 1000000).toStringAsFixed(2).replaceAll('.', ',');
String paceLabel(int ms, int mm) {
  if (mm <= 0) return '—';
  final seconds = (ms * 1000 / mm).round();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')} /km';
}

abstract class GpsSource {
  Future<void> authorize();
  Stream<GpsFix> fixes();
}
