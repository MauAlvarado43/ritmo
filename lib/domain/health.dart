import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';

const samsungHealthPackage = 'com.sec.android.app.shealth';
const healthKinds = {
  'steps': 'Pasos',
  'exercise': 'Sesiones',
  'weight': 'Peso',
  'heart': 'Pulso',
  'sleep': 'Sueño',
  'nutrition': 'Alimentación',
  'distance': 'Distancia',
};

Object? _canonical(Object? value) {
  if (value is Map) {
    final keys = value.keys.cast<String>().toList()..sort();
    return {for (final key in keys) key: _canonical(value[key])};
  }
  if (value is List) return value.map(_canonical).toList();
  return value;
}

/// Versioned Android contract. The hash excludes mutable import timestamps.
class ImportedHealthRecord {
  ImportedHealthRecord._(this.envelope, this.metricValue, this.sampleCount);
  final Map<String, dynamic> envelope;
  final int? metricValue;
  final int sampleCount;
  String get kind => envelope['kind'] as String;
  String get externalId => envelope['externalId'] as String;
  String get sourcePackage => envelope['sourcePackage'] as String;
  int get startMs => envelope['startMs'] as int;
  int get endMs => envelope['endMs'] as int;
  int get offsetMinutes => envelope['offsetMinutes'] as int;
  int get modifiedMs => envelope['modifiedMs'] as int;
  Map<String, dynamic> get data =>
      Map<String, dynamic>.from(envelope['data'] as Map);
  String get id => const Uuid().v5(
    Namespace.url.value,
    jsonEncode(['health-connect', sourcePackage, kind, externalId]),
  );
  String get payloadJson => jsonEncode(
    _canonical({
      'version': 1,
      'kind': kind,
      'startMs': startMs,
      'endMs': endMs,
      'offsetMinutes': envelope['offsetDerived'] == true ? null : offsetMinutes,
      'data': data,
    }),
  );
  String get hash => sha256.convert(utf8.encode(payloadJson)).toString();

  factory ImportedHealthRecord.fromMap(Map<String, dynamic> input) {
    Never invalid() => throw const AppFailure(
      'Registro de salud inválido. La importación no se aplicó.',
    );
    if (input['version'] != 1 ||
        !healthKinds.containsKey(input['kind']) ||
        input['sourcePackage'] != samsungHealthPackage ||
        input['externalId'] is! String ||
        (input['externalId'] as String).trim().isEmpty ||
        (input['externalId'] as String).length > 500 ||
        (input['offsetDerived'] != null && input['offsetDerived'] is! bool) ||
        input['data'] is! Map) {
      invalid();
    }
    int integer(Object? value, {int? min, int? max}) {
      if (value is! int ||
          (min != null && value < min) ||
          (max != null && value > max)) {
        invalid();
      }
      return value;
    }

    final start = integer(input['startMs'], min: -2208988800000);
    final end = integer(input['endMs'], min: start);
    integer(input['offsetMinutes'], min: -840, max: 840);
    integer(input['modifiedMs'], min: 0);
    final data = Map<String, dynamic>.from(input['data'] as Map);
    int? value;
    var sampleCount = 0;
    switch (input['kind']) {
      case 'steps':
      case 'distance':
        value = integer(
          data[input['kind'] == 'steps' ? 'count' : 'millimeters'],
          min: 0,
        );
        final day = data['day'];
        if (day is! String ||
            !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(day) ||
            data['aggregation'] != 'health-connect' ||
            input['externalId'] != '${input['kind']}-day:$day') {
          invalid();
        }
        try {
          if (dateKey(DateTime.parse(day)) != day) invalid();
        } on FormatException {
          invalid();
        }
      case 'weight':
        value = integer(data['grams'], min: 1);
      case 'heart':
        final samples = data['samples'];
        if (samples is! List || samples.isEmpty) invalid();
        value = 0;
        for (final item in samples) {
          if (item is! Map) invalid();
          integer(item['timeMs'], min: start, max: end);
          value = value! + integer(item['bpm'], min: 1, max: 400);
          sampleCount++;
        }
      case 'sleep':
        value = end - start;
        if (data['stages'] is! List) invalid();
        for (final stage in data['stages'] as List) {
          if (stage is! Map) invalid();
          final a = integer(stage['startMs'], min: start, max: end);
          integer(stage['endMs'], min: a, max: end);
          integer(stage['stage'], min: 0);
        }
      case 'exercise':
        integer(data['type'], min: 0);
        value = end - start;
      case 'nutrition':
        for (final key in [
          'energyMilliKcal',
          'proteinMilliGrams',
          'carbsMilliGrams',
          'fatMilliGrams',
        ]) {
          if (data[key] != null) integer(data[key], min: 0);
        }
        value = data['energyMilliKcal'] as int?;
    }
    return ImportedHealthRecord._(
      Map<String, dynamic>.from(input),
      value,
      sampleCount,
    );
  }
}
