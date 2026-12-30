import 'doc.dart';

// ---- food
typedef Macros = ({double kcal, double protein, double carbs, double fat});

Macros sumFoods(Iterable items) {
  double k = 0, p = 0, c = 0, f = 0;
  for (final i in items) {
    final q = (i['quantity'] as num? ?? 1).toDouble();
    k += (i['kcal'] as num? ?? 0) * q;
    p += (i['protein'] as num? ?? 0) * q;
    c += (i['carbs'] as num? ?? 0) * q;
    f += (i['fat'] as num? ?? 0) * q;
  }
  return (kcal: k, protein: p, carbs: c, fat: f);
}

/// Those of something that already has them added up: a food, a meal or a diet.
Macros macrosOf(Map d) => (
  kcal: (d['kcal'] as num? ?? 0).toDouble(),
  protein: (d['protein'] as num? ?? 0).toDouble(),
  carbs: (d['carbs'] as num? ?? 0).toDouble(),
  fat: (d['fat'] as num? ?? 0).toDouble(),
);

extension MacrosDoc on Macros {
  Doc get asDoc => {'kcal': kcal, 'protein': protein, 'carbs': carbs, 'fat': fat};
}

/// One portion of a food, to put in a meal.
Doc portionOf(Doc food) => {
  for (final k in ['name', 'portion', 'kcal', 'protein', 'carbs', 'fat']) k: food[k],
  'quantity': 1,
};

/// Half a portion more or less. With nothing left it leaves the list.
void changePortions(List items, int i, double by) {
  final quantity = (items[i]['quantity'] as num) + by;
  quantity <= 0 ? items.removeAt(i) : items[i]['quantity'] = quantity;
}
