import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../domain/nutrition.dart';

/// A diet being written: its day's targets and its meals.
class DietDraft {
  DietDraft([this.of])
    : meals = of == null
          ? [_meal('Desayuno', '08:00'), _meal('Comida', '14:30'), _meal('Cena', '20:30')]
          : [
              for (final m in of['meals'])
                {
                  ...Doc.from(m),
                  'items': [for (final i in m['items']) Doc.from(i)],
                },
            ];
  final Doc? of;
  final List<Doc> meals;

  static Doc _meal(String name, String time) => {'name': name, 'time': time, 'items': <Doc>[]};

  void addMeal() => meals.add(_meal('Colación', '17:30'));

  /// The sum of the meals, by name.
  Doc get total => sumFoods([for (final m in meals) ...m['items'] as List]).asDoc;

  /// The target as it was written. One that was the sum of the meals is left empty, to go on being so.
  String targetOf(String key) {
    final kept = of?[key] as num? ?? 0;
    final sum = sumFoods([for (final m in of?['meals'] as List? ?? []) ...m['items'] as List])
        .asDoc;
    return kept == 0 || kept == (sum[key] as num).round() ? '' : '$kept';
  }

  /// The targets written, or the sum of the meals where there are none.
  Doc build({required String name, required String notes, required Map<String, String> targets}) {
    final sum = total;
    return {
      if (of?['id'] != null) 'id': of!['id'],
      'name': name.trim(),
      'notes': notes.trim(),
      'meals': meals,
      for (final MapEntry(:key, :value) in targets.entries)
        key: (readNumber(value) ?? sum[key] as num).round(),
    };
  }
}
