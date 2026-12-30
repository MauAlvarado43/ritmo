import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/body_metrics.dart';

/// What the measurements say about the body today. Estimates, and only with the data they need.
class BodySummary {
  BodySummary()
    : weights = store.series('weight_kg'),
      _sex = store.user['sex'],
      _height = store.user['height_cm'],
      _waist = store.latest('waist'),
      _neck = store.latest('neck'),
      _hip = store.latest('hip');
  final List<(DateTime, double)> weights;
  final String? _sex;
  final num? _height;
  final double? _waist, _neck, _hip;

  double? get weight => weights.lastOrNull?.$2;
  double? get index => bmi(weight, _height);
  double? get fat => bodyFat(_sex, _height, _waist, _neck, _hip);

  /// Kilos that are not fat.
  double? get lean {
    final kg = weight, percent = fat;
    return kg == null || percent == null ? null : kg * (1 - percent / 100);
  }

  double? get resting {
    final born = store.user['birth_date'];
    return restingKcal(_sex, weight, _height, born == null ? null : age(parseDay(born)));
  }

  /// What is needed to estimate the fat.
  List<String> get missing => [
    if (_sex == null) 'sexo',
    if (_height == null) 'estatura',
    if (_waist == null) 'cintura',
    if (_neck == null) 'cuello',
    if (_sex == 'f' && _hip == null) 'cadera',
  ];

  /// «−2.4 kg en 6 semanas»
  String get change {
    final (since, first) = weights.first;
    final (until, last) = weights.last;
    final weeks = (daysBetween(since, until) / 7).round();
    return '${signed(last - first)} kg en ${plural(weeks < 1 ? 1 : weeks, 'semana', 'semanas')}';
  }
}
