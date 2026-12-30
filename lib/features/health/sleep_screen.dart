import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../devices/devices.dart';
import '../../domain/doc.dart';
import '../../domain/sleep.dart';
import '../../ui/charts/chart.dart';
import '../../ui/charts/night_chart.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import 'health_connect.dart';
import 'sleep_form.dart';

/// The nights: from the watch, or written by hand.
class SleepScreen extends LiveWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nights = store.nights;
    return Screen(
      title: 'Sueño',
      actions: [LinkButton('Anotar', Icons.add, () => push(context, const SleepForm()))],
      onRefresh: devices.refresh,
      children: [
        const ConnectHealthCard('Tus noches llegan solas desde Samsung Health u otra app.'),
        if (nights.isEmpty)
          const EmptyState(Icons.bedtime_outlined, 'Todavía no hay noches')
        else ...[
          _LastNight(nights.first),
          if (nights.length > 1) ...[
            const SectionTitle('Últimas noches'),
            Chart(
              [
                for (final n in nights.take(14).toList().reversed)
                  ChartPoint(shortDate(at(n['ended_at'])), sleptIn(n) / 60),
              ],
              goal: (store.goals['sleep_min'] as num) / 60,
              label: 'Horas dormidas',
              format: (v) => '${number(v, 1)} h',
            ),
          ],
          const SectionTitle('Historial'),
          for (final night in nights.take(30)) _NightRow(night),
        ],
        const HealthPermissions(),
      ],
    );
  }
}

class _LastNight extends StatelessWidget {
  const _LastNight(this.night);
  final Doc night;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin, start = at(night['started_at']), end = at(night['ended_at']);
    final stages = night['stages'] as List? ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${ago(end)}, ${clock(start)} a ${clock(end)}', style: TextStyle(color: skin.muted)),
        Text(duration(sleptIn(night) * 60), style: numStyle(46, color: skin.ink)),
        const SizedBox(height: 14),
        if (stages.isNotEmpty) NightChart(stages, height: 110, legend: true),
      ],
    );
  }
}

/// One written by hand opens to correct it.
class _NightRow extends StatelessWidget {
  const _NightRow(this.night);
  final Doc night;

  @override
  Widget build(BuildContext context) => ListRow(
    onTap: night['source'] == 'health' ? null : () => push(context, SleepForm(of: night)),
    child: Row(
      children: [
        Expanded(child: Text(fullDate(at(night['ended_at'])))),
        Text(duration(sleptIn(night) * 60), style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
