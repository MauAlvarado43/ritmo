import '../core/format.dart';
import '../domain/doc.dart';

/// What Ritmo 0.8 and earlier called each group, in terms of the body map.
const oldMuscles = <String, List<String>>{
  'Pecho': ['chest'],
  'Espalda': ['upper-back'],
  'Lumbar': ['lower-back'],
  'Trapecio': ['trapezius'],
  'Hombros': ['deltoids'],
  'Bíceps': ['biceps'],
  'Tríceps': ['triceps'],
  'Antebrazo': ['forearm'],
  'Piernas': ['quadriceps', 'hamstring'],
  'Cuádriceps': ['quadriceps'],
  'Isquiotibiales': ['hamstring'],
  'Aductores': ['adductors'],
  'Abductores': ['gluteal'],
  'Pantorrillas': ['calves'],
  'Glúteos': ['gluteal'],
  'Abdomen': ['abs'],
  'Cuerpo completo': ['quadriceps', 'upper-back', 'chest'],
};

/// How people call some exercises, and their name in the catalog. When a name alone could be two of them, it goes with
/// the muscle.
const _aliases = {
  'press banca': 'press de banca',
  'press de pecho': 'press de banca',
  'press plano': 'press de banca',
  'bench press': 'press de banca',
  'press de banca plano': 'press de banca',
  'press de hombro': 'press militar',
  'press de hombros': 'press militar',
  'sentadillas': 'sentadilla',
  'sentadilla con barra': 'sentadilla',
  'squat': 'sentadilla',
  'dominadas': 'dominada',
  'jalon': 'jalon al pecho',
  'jalones': 'jalon al pecho',
  'jalones al pecho': 'jalon al pecho',
  'jalon frontal': 'jalon al pecho',
  'elevaciones laterales': 'elevacion lateral',
  'curl': 'curl de biceps',
  'curl con mancuernas': 'curl de biceps',
  'curl biceps': 'curl de biceps',
  'extension de triceps en polea': 'extension de triceps',
  'triceps en polea': 'extension de triceps',
  'prensa de pierna': 'prensa',
  'prensa de piernas': 'prensa',
  'extensiones de pierna': 'extension de pierna',
  'extension de cuadriceps': 'extension de pierna',
  'hip thrust': 'empuje de cadera',
  'remo en polea': 'remo sentado',
  'remo en polea baja': 'remo sentado',
  'planchas': 'plancha',
  'press inclinado con mancuernas': 'press inclinado',
  'pantorrillas': 'pantorrilla de pie',
  'elevacion de pantorrillas': 'pantorrilla de pie',
  'copas': 'copa',
  'copa con mancuerna': 'copa',
  'extension soga': 'jalon de triceps con cuerda',
  'extension con soga': 'jalon de triceps con cuerda',
  'extension con cuerda': 'jalon de triceps con cuerda',
  'extension de triceps con soga': 'jalon de triceps con cuerda',
  'triceps con soga': 'jalon de triceps con cuerda',
  'triceps con cuerda': 'jalon de triceps con cuerda',
  'jalon de triceps con soga': 'jalon de triceps con cuerda',
  'patada triceps': 'patada de triceps',
  'patadas triceps': 'patada de triceps',
  'patada gluteal': 'patada de gluteo',
  'patadas gluteal': 'patada de gluteo',
};

/// Finds exercises of the catalog by how a person calls them.
class CatalogNames {
  CatalogNames(List<Doc> catalog)
    : _named = {
        for (final e in catalog)
          for (final name in e['also'] as List? ?? []) keyOf(name): e,
        for (final e in catalog) keyOf(e['name']): e,
      };
  final Map<String, Doc> _named;

  static String keyOf(Object? name) => plain('$name'.trim()).replaceAll(RegExp(r'\s+'), ' ');

  Doc? find(Object? name, List muscles) {
    final key = keyOf(name);
    return _named[key] ?? _named[_aliases[key]] ?? _named[_aliases['$key ${muscles.firstOrNull}']];
  }
}
