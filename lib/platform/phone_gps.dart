import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/running.dart';

class PhoneGps implements GpsSource {
  @override
  Future<void> authorize() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppFailure(
        'Activa la ubicación del teléfono para medir distancia.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const AppFailure(
        'Se necesita permiso de ubicación. Puedes concederlo en los ajustes de la app.',
      );
    }
    final accuracy = await Geolocator.getLocationAccuracy();
    if (accuracy == LocationAccuracyStatus.reduced) {
      throw const AppFailure(
        'Activa ubicación precisa para medir tu recorrido.',
      );
    }
  }

  @override
  Stream<GpsFix> fixes() =>
      Geolocator.getPositionStream(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 3,
          forceLocationManager: true,
          intervalDuration: const Duration(seconds: 2),
          foregroundNotificationConfig: const ForegroundNotificationConfig(
            notificationTitle: 'Ritmo · Carrera en curso',
            notificationText: 'Midiendo distancia con GPS. Pausa desde la app.',
            notificationIcon: AndroidResource(name: 'ic_stat_run'),
            notificationChannelName: 'Carreras de Ritmo',
            enableWakeLock: true,
            setOngoing: true,
          ),
        ),
      ).map(
        (p) => GpsFix(
          p.latitude,
          p.longitude,
          p.accuracy,
          p.timestamp.millisecondsSinceEpoch,
        ),
      );
}
