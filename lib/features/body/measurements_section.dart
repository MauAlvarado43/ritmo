import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/body_metrics.dart';
import '../../ui/charts/sparkline.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/section_title.dart';
import 'measurement_screen.dart';

/// Besides the main ones: the latest of each and how much it has changed.
class MeasurementsSection extends LiveWidget {
  const MeasurementsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final (part, name, unit) in moreParts)
        if (store.series(part) case final all when all.isNotEmpty)
          _MeasurementRow(part, name, unit, [for (final (_, v) in all) v]),
    ];
    return rows.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [const SectionTitle('Más medidas'), ...rows],
          );
  }
}

class _MeasurementRow extends StatelessWidget {
  const _MeasurementRow(this.part, this.name, this.unit, this.values);
  final String part, name, unit;
  final List<double> values;

  @override
  Widget build(BuildContext context) => ListRow(
    onTap: () => push(context, MeasurementScreen(part)),
    child: Row(
      children: [
        Expanded(child: Text(name)),
        Sparkline(values),
        const SizedBox(width: 18),
        SizedBox(
          width: 74,
          child: Text(
            '${trim(values.last)} $unit',
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(
          width: 50,
          child: Text(
            values.length < 2 ? '' : signed(values.last - values.first),
            textAlign: TextAlign.right,
            style: TextStyle(color: context.skin.muted),
          ),
        ),
      ],
    ),
  );
}
