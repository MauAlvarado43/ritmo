import 'package:fitness_local_first/domain/chart_value.dart';

class HealthDashboard {
  const HealthDashboard(this.counts, this.total, this.charts);
  final Map<String, int> counts, total;
  final Map<String, List<ChartValue>> charts;
  int get recordCount => counts.values.fold(0, (a, b) => a + b);
}
