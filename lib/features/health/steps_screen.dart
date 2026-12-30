import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../devices/devices.dart';
import '../../ui/charts/chart.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/progress_bar.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import 'health_connect.dart';

/// The steps of each day, as the watch or the phone counts them.
class StepsScreen extends LiveWidget {
  const StepsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin, goal = store.goals['steps'] as num, now = store.stepsOn(today) ?? 0;
    final days = [for (var i = 13; i >= 0; i--) addDays(today, -i)];
    final counted = [
      for (final day in days.reversed)
        if (store.stepsOn(day) case final steps?) (day, steps),
    ];
    return Screen(
      title: 'Pasos',
      onRefresh: devices.refresh,
      children: [
        const ConnectHealthCard('Tus pasos llegan solos desde Samsung Health u otra app.'),
        if (counted.isEmpty)
          const EmptyState(Icons.directions_walk, 'Todavía no hay pasos')
        else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(number(now), style: numStyle(46, color: skin.ink)),
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 6),
                child: Text('de ${number(goal)} hoy', style: TextStyle(color: skin.muted)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressBar(now / goal, height: 8),
          const SectionTitle('Últimos 14 días'),
          Chart(
            [
              for (final day in days)
                ChartPoint(shortDate(day), (store.stepsOn(day) ?? 0).toDouble()),
            ],
            goal: goal.toDouble(),
            label: 'Pasos por día',
            format: number,
          ),
          const SectionTitle('Historial'),
          for (final (day, steps) in counted) DetailRow(fullDate(day), number(steps)),
        ],
        const HealthPermissions(),
      ],
    );
  }
}
