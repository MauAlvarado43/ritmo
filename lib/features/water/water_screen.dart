import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/charts/chart.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/day_switcher.dart';
import '../../ui/widgets/progress_bar.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import 'add_water.dart';

/// What was drunk each day, against the target.
class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});
  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> with LiveState {
  /// Null for today, so that it goes on to the next day if the app stays open.
  DateTime? _chosen;
  DateTime get _day => _chosen ?? today;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin, goal = store.goals['water_ml'] as num, total = store.waterOn(_day);
    final drunk = [
      for (final w in store.list('water'))
        if (w['day'] == iso(_day)) w,
    ];
    return Screen(
      title: 'Agua',
      children: [
        DaySwitcher(
          _day,
          onChanged: (d) => setState(() => _chosen = iso(d) == iso(today) ? null : d),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${trim(total / 1000)} L', style: numStyle(52, color: skin.ink)),
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 7),
              child: Text('de ${trim(goal / 1000)} L', style: TextStyle(color: skin.muted)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ProgressBar(total / goal, height: 8),
        const SizedBox(height: 18),
        Row(
          children: [
            for (final (i, ml) in const [250, 500].indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  '$ml ml',
                  Icons.water_drop_outlined,
                  () => addWater(context, ml, day: _day),
                ),
              ),
            ],
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                'Otra',
                Icons.edit_outlined,
                () => askWater(context, day: _day),
                look: ButtonLook.plain,
              ),
            ),
          ],
        ),
        if (drunk.isNotEmpty) const SectionTitle('Anotado'),
        for (final w in drunk.reversed)
          ListRow(
            child: Row(
              children: [
                Expanded(child: Text('${number(w['ml'])} ml')),
                IconButton(
                  tooltip: 'Quitar ${w['ml']} ml',
                  icon: Icon(Icons.close, color: skin.muted),
                  onPressed: () => store.remove('water', w['id']),
                ),
              ],
            ),
          ),
        const SectionTitle('Últimos 14 días'),
        Chart(
          [
            for (var i = 13; i >= 0; i--)
              ChartPoint(shortDate(addDays(today, -i)), store.waterOn(addDays(today, -i)) / 1000),
          ],
          goal: goal / 1000,
          label: 'Litros por día',
          format: (v) => '${trim(v)} L',
        ),
      ],
    );
  }
}
