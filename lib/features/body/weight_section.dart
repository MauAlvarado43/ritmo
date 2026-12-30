import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/charts/chart.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/section_title.dart';
import 'body_summary.dart';

/// How the weight has changed. Nothing until there are two to compare.
class WeightSection extends StatelessWidget {
  const WeightSection(this.body, {super.key});
  final BodySummary body;

  @override
  Widget build(BuildContext context) {
    final all = body.weights;
    if (all.length < 2) return const SizedBox.shrink();
    final recent = all.length > 40 ? all.sublist(all.length - 40) : all;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Peso',
          aside: Text(body.change, style: TextStyle(color: context.skin.muted)),
        ),
        Chart(
          [for (final (day, kg) in recent) ChartPoint(shortDate(day), kg)],
          line: true,
          height: 150,
          label: 'Peso',
          format: (v) => '${number(v, 1)} kg',
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
