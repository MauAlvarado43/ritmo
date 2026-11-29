import 'package:fitness_local_first/domain/chart_value.dart';

class Stats {
  const Stats({
    required this.sessions,
    required this.sets,
    required this.km,
    required this.kcal,
    required this.foodDays,
    required this.days,
    required this.groups,
    required this.progress,
    required this.heart,
    required this.heartSampleCount,
    this.sleepPhases = const {},
  });
  final int sessions, sets, kcal, foodDays;
  final double km;
  final Map<String, List<ChartValue>> days;
  final Map<String, int> groups;
  final Map<String, List<ChartValue>> progress;
  final List<ChartValue> heart;
  final int heartSampleCount;
  final Map<String, List<ChartValue>> sleepPhases;
}
