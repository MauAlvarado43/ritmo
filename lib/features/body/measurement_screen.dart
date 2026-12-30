import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/body_metrics.dart';
import '../../ui/charts/chart.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import 'measure_form.dart';

class MeasurementScreen extends LiveWidget {
  const MeasurementScreen(this.part, {super.key});
  final String part;
  @override
  Widget build(BuildContext context) {
    final (_, name, unit) = bodyParts.firstWhere((x) => x.$1 == part);
    final s = store.series(part),
        rows = store.list('measurements').where((m) => m[part] != null).toList()
          ..sort((a, b) => '${b['day']}'.compareTo('${a['day']}'));
    return Screen(
      title: name,
      actions: [LinkButton('Medirme', Icons.straighten, () => push(context, const MeasureForm()))],
      children: [
        if (s.length > 1)
          Chart(
            [for (final (d, v) in s) ChartPoint(shortDate(d), v)],
            line: true,
            height: 210,
            label: name,
            format: (v) => '${number(v, 1)} $unit',
          ),
        const SizedBox(height: 12),
        for (final m in rows)
          ListRow(
            onTap: () => push(context, MeasureForm(of: m)),
            child: Row(
              children: [
                Expanded(child: Text(longDate(parseDay(m['day'])))),
                if (m['source'] == 'health')
                  Text('Del reloj  ', style: TextStyle(color: context.skin.muted)),
                Text('${trim(m[part])} $unit', style: const TextStyle(fontWeight: FontWeight.w600)),
                Icon(Icons.chevron_right, color: context.skin.muted),
              ],
            ),
          ),
      ],
    );
  }
}
