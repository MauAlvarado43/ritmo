import 'dart:math';

import 'doc.dart';

/// The name of each muscle and the group where one looks for its exercises.
const muscles = {
  'chest': ('Pecho', 'Pecho'),
  'upper-back': ('Espalda', 'Espalda'),
  'lower-back': ('Zona lumbar', 'Espalda'),
  'trapezius': ('Trapecio', 'Espalda'),
  'neck': ('Cuello', 'Espalda'),
  'deltoids': ('Hombro', 'Hombro'),
  'quadriceps': ('Cuádriceps', 'Cuádriceps'),
  'hamstring': ('Femoral', 'Femoral'),
  'calves': ('Pantorrilla', 'Pantorrilla'),
  'adductors': ('Aductores', 'Aductores'),
  'tibialis': ('Tibial', 'Pantorrilla'),
  'gluteal': ('Glúteo', 'Glúteo'),
  'biceps': ('Bíceps', 'Bíceps'),
  'triceps': ('Tríceps', 'Tríceps'),
  'forearm': ('Antebrazo', 'Antebrazo'),
  'abs': ('Core', 'Core'),
};

const groups = [
  'Pecho',
  'Espalda',
  'Hombro',
  'Bíceps',
  'Tríceps',
  'Antebrazo',
  'Core',
  'Glúteo',
  'Cuádriceps',
  'Femoral',
  'Pantorrilla',
  'Aductores',
];

const levels = ['Principiante', 'Intermedio', 'Avanzado'];

String muscleNames(Iterable keys) => keys.map((k) => muscles[k]?.$1 ?? '$k').join(', ');

/// How much each muscle worked, from 1 to 3, over a group of sets.
Map<String, int> muscleLoad(Iterable<Doc> sets) {
  final count = <String, int>{};
  for (final s in sets) {
    for (final m in s['muscles'] as List? ?? []) {
      count['$m'] = (count['$m'] ?? 0) + 1;
    }
  }
  final top = count.values.fold(1, max);
  return count.map((k, v) => MapEntry(k, (v / top * 3).ceil()));
}
