import 'package:flutter/services.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/health_access.dart';

class AndroidHealthSource implements HealthSource {
  static const channel = MethodChannel('dev.localfirst.fitness/health-connect');
  @override
  Future<HealthAccess> status() async => HealthAccess.fromMap(
    (await channel.invokeMapMethod<Object?, Object?>('status'))!,
  );
  @override
  Future<HealthAccess> authorize(
    Set<String> kinds, {
    required bool history,
  }) async => HealthAccess.fromMap(
    (await channel.invokeMapMethod<Object?, Object?>('requestPermissions', {
      'kinds': kinds.toList(),
      'history': history,
    }))!,
  );
  @override
  Future<HealthPage> readPage(
    String kind,
    DateTime start,
    DateTime endExclusive,
    String? token,
  ) async {
    final m = (await channel.invokeMapMethod<String, dynamic>('readPage', {
      'kind': kind,
      'startMs': start.millisecondsSinceEpoch,
      'endMs': endExclusive.millisecondsSinceEpoch,
      'startDay': dateKey(start),
      'endDayExclusive': dateKey(endExclusive),
      'pageToken': token,
    }))!;
    return HealthPage(
      (m['records'] as List)
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList(),
      m['nextPageToken'] as String?,
    );
  }

  @override
  Future<void> openSettings() => channel.invokeMethod<void>('openSettings');
}
