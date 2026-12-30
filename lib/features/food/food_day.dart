import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/nutrition.dart';

/// What was eaten in a day next to what the diet asks.
class FoodDay {
  FoodDay(this.day) : meals = store.mealsOn(day), diet = store.myDiet;
  final DateTime day;
  final List<Doc> meals;
  final Doc? diet;

  bool get isToday => iso(day) == iso(today);
  late final Macros eaten = sumFoods([for (final m in meals) macrosOf(m).asDoc]);

  /// The meals of the diet.
  late final List<Doc> planned = [for (final m in diet?['meals'] as List? ?? []) Doc.from(m)];

  /// The logged meal that fulfills each one of the diet. Two may be called the same, so each logged
  /// meal goes to a single one: that of its hour or, if the hour was corrected, the nearest.
  late final Map<int, Doc> _fulfilled = () {
    final found = <int, Doc>{}, left = [...meals];
    bool same(int i, Doc meal) => !found.containsKey(i) && planned[i]['name'] == meal['name'];
    void match(bool Function(int i, Doc meal) fits) {
      for (final meal in [...left]) {
        final free = [
          for (var i = 0; i < planned.length; i++)
            if (same(i, meal) && fits(i, meal)) i,
        ]..sort((a, b) => _apart(planned[a], meal).compareTo(_apart(planned[b], meal)));
        if (free.isEmpty) continue;
        found[free.first] = meal;
        left.remove(meal);
      }
    }

    match((i, meal) => planned[i]['time'] == meal['time']);
    match((_, meal) => meal['from_diet'] == true);
    return found;
  }();

  /// Minutes between the hours of two meals.
  static int _apart(Doc a, Doc b) {
    int minutes(Doc m) {
      final parts = '${m['time']}'.split(':').map(int.tryParse).toList();
      return parts.length < 2 ? 0 : (parts[0] ?? 0) * 60 + (parts[1] ?? 0);
    }

    return (minutes(a) - minutes(b)).abs();
  }

  /// The logged meal that fulfills one of the diet.
  Doc? logged(Doc plan) => _fulfilled[planned.indexWhere((p) => identical(p, plan))];

  /// What was eaten outside of the diet.
  List<Doc> get extra {
    final fromDiet = [for (final plan in planned) logged(plan)];
    return [
      for (final m in meals)
        if (!fromDiet.any((x) => identical(x, m))) m,
    ];
  }

  /// Checks a meal of the diet as eaten, or takes it back.
  Future<void> toggle(Doc plan) {
    if (logged(plan) case final done?) return store.remove('meals', done['id']);
    return store.put('meals', newId(), {
      'day': iso(day),
      'time': '${plan['time']}'.isEmpty ? clock(DateTime.now()).padLeft(5, '0') : plan['time'],
      'name': plan['name'],
      'items': plan['items'],
      ...sumFoods(plan['items']).asDoc,
      'from_diet': true,
    });
  }
}
