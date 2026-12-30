import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/charts/chart.dart';
import '../../ui/widgets/section_title.dart';
import 'food_day.dart';

/// The calories of the last two weeks.
class KcalHistory extends LiveWidget {
  const KcalHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final days = [for (var i = 13; i >= 0; i--) addDays(today, -i)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Últimos 14 días'),
        Chart(
          [for (final day in days) ChartPoint(shortDate(day), FoodDay(day).eaten.kcal)],
          goal: (store.goals['kcal'] as num).toDouble(),
          label: 'Calorías por día',
          format: number,
        ),
      ],
    );
  }
}
