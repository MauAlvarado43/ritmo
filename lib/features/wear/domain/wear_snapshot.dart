import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/workout.dart';

class WearSnapshot {
  WearSnapshot(this.payload, this.hash) {
    if (utf8.encode(payload).length > 90000 ||
        sha256.convert(utf8.encode(payload)).toString() != hash) {
      invalid();
    }
    final envelope = jsonDecode(payload) as Map<String, dynamic>;
    if (envelope['version'] != 2 ||
        !['workout', 'run'].contains(envelope['kind'])) {
      invalid();
    }
    kind = envelope['kind'] as String;
    session = envelope['session'] as Map<String, dynamic>;
    final s = session;
    uuid(s['id']);
    uuid(s['originDeviceId']);
    integer(s['revision'], 1, 2147483647);
    name(s['title']);
    if (!['in_progress', 'completed'].contains(s['status'])) invalid();
    if (dateKey(parseDay(s['performedOn'] as String)) != s['performedOn']) {
      invalid();
    }
    integer(s['startedAtMs'], 1, 4102444800000);
    integer(s['createdAtMs'], 1, s['updatedAtMs'] as int);
    integer(s['updatedAtMs'], s['startedAtMs'] as int, 4102444800000);
    integer(s['startedOffsetMinutes'], -840, 840);
    if (s['owner'] != null && !['phone', 'watch'].contains(s['owner'])) {
      invalid();
    }
    if (s['ownerGeneration'] != null) {
      integer(s['ownerGeneration'], 0, 2147483647);
    }
    if (s['writerDeviceId'] != null) uuid(s['writerDeviceId']);
    integer(s['elapsedMs'], 0, 31536000000);
    if (s['timerStartedAtMs'] != null) {
      integer(
        s['timerStartedAtMs'],
        s['startedAtMs'] as int,
        s['updatedAtMs'] as int,
      );
    }
    if (s['status'] == 'completed') {
      integer(
        s['completedAtMs'],
        s['startedAtMs'] as int,
        s['updatedAtMs'] as int,
      );
      if (s['timerStartedAtMs'] != null) invalid();
    } else if (s['completedAtMs'] != null) {
      invalid();
    }
    if (s['deletedAtMs'] != null) {
      integer(
        s['deletedAtMs'],
        s['startedAtMs'] as int,
        s['updatedAtMs'] as int,
      );
    }
    final segments = s['segments'] as List? ?? [];
    if (segments.length > 1000) invalid();
    var end = s['startedAtMs'] as int;
    final segmentIds = <String>{};
    for (final segment in segments) {
      uuid(segment['id']);
      if (!segmentIds.add(segment['id'] as String)) invalid();
      integer(segment['startAtMs'], end, s['updatedAtMs'] as int);
      integer(
        segment['endAtMs'],
        segment['startAtMs'] as int,
        s['updatedAtMs'] as int,
      );
      end = segment['endAtMs'] as int;
    }
    if (s['currentSegmentId'] != null) {
      uuid(s['currentSegmentId']);
      if (s['timerStartedAtMs'] != null &&
          (s['timerStartedAtMs'] as int) < end) {
        invalid();
      }
    }
    if (kind == 'run') {
      integer(s['distanceMm'], 0, 1000000000);
      return;
    }
    if (!(s['focus'] as String).split(' + ').every(muscleGroups.contains)) {
      invalid();
    }
    if (s['routineId'] != null) uuid(s['routineId']);
    final ids = <String>{s['id'] as String};
    final exercises = s['exercises'] as List;
    if (exercises.isEmpty || exercises.length > 100) invalid();
    var total = 0;
    for (var i = 0; i < exercises.length; i++) {
      final e = exercises[i] as Map;
      uuid(e['id']);
      if (!ids.add(e['id'] as String)) invalid();
      name(e['name']);
      if (!muscleGroups.contains(e['muscleGroup']) || e['position'] != i) {
        invalid();
      }
      integer(
        e['createdAtMs'],
        s['startedAtMs'] as int,
        s['updatedAtMs'] as int,
      );
      if (e['targetSets'] != null) integer(e['targetSets'], 1, 50);
      if (e['targetReps'] != null) integer(e['targetReps'], 1, 1000);
      integer(e['defaultMilliLb'], 0, 4400000);
      if (e['lastReps'] != null) integer(e['lastReps'], 1, 1000);
      if (e['lastMilliLb'] != null) integer(e['lastMilliLb'], 0, 4400000);
      final sets = e['sets'] as List;
      if (sets.length > 1000) invalid();
      total += sets.length;
      for (var j = 0; j < sets.length; j++) {
        final set = sets[j] as Map;
        uuid(set['id']);
        if (!ids.add(set['id'] as String) || set['position'] != j) invalid();
        integer(set['repetitions'], 1, 1000);
        integer(set['weightMilliLb'], 0, 4400000);
        if (set['weightGrams'] != milliLbToGrams(set['weightMilliLb'] as int)) {
          invalid();
        }
        integer(
          set['recordedAtMs'],
          s['startedAtMs'] as int,
          s['updatedAtMs'] as int,
        );
      }
    }
    if (s['status'] == 'completed' && total == 0 && s['deletedAtMs'] == null) {
      invalid();
    }
    if (s['uiPhase'] != null &&
        !['pick', 'record', 'rest', 'done'].contains(s['uiPhase'])) {
      invalid();
    }
    if (s['selectedExerciseId'] != null &&
        !exercises.any((e) => e['id'] == s['selectedExerciseId'])) {
      invalid();
    }
    if (s['restElapsedMs'] != null) integer(s['restElapsedMs'], 0, 31536000000);
    final windows = s['exerciseWindows'] as List? ?? [];
    if (windows.length > 1000) invalid();
    var previous = s['startedAtMs'] as int;
    for (final w in windows) {
      if (!exercises.any((e) => e['id'] == w['exerciseId'])) invalid();
      integer(w['startMs'], previous, s['updatedAtMs'] as int);
      if (w['endMs'] != null) {
        integer(w['endMs'], w['startMs'] as int, s['updatedAtMs'] as int);
        previous = w['endMs'] as int;
      } else {
        if (w != windows.last) invalid();
      }
    }
  }
  final String payload, hash;
  late final String kind;
  late final Map<String, dynamic> session;
  String get id => session['id'] as String;
  int get revision => session['revision'] as int;
  bool get complete => session['status'] == 'completed';
  static Never invalid() =>
      throw const AppFailure('Datos de entrenamiento del reloj inválidos.');
  static void uuid(dynamic value) {
    if (value is! String ||
        !RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(value)) {
      invalid();
    }
  }

  static void integer(dynamic value, int low, int high) {
    if (value is! int || value < low || value > high) invalid();
  }

  static void name(dynamic value) {
    if (value is! String || value.trim().isEmpty || value.length > 100) {
      invalid();
    }
  }
}
