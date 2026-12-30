import 'package:flutter/material.dart';

import '../../domain/doc.dart';
import '../../domain/strength.dart';
import '../../ui/charts/chart.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/surface_card.dart';
import '../../ui/widgets/tag.dart';
import 'workout_detail.dart';

/// An exercise in which one did better than ever.
class RecordCard extends StatelessWidget {
  const RecordCard(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Row(
      children: [
        Icon(Icons.emoji_events_outlined, color: context.skin.link),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Marca nueva', style: TextStyle(fontWeight: FontWeight.w600)),
              Text(text, style: TextStyle(color: context.skin.muted)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// What was done of an exercise.
class ExerciseSetsRow extends StatelessWidget {
  const ExerciseSetsRow(this.name, this.sets, {super.key});
  final String name;
  final List<Doc> sets;

  @override
  Widget build(BuildContext context) => ListRow(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 6, children: [for (final s in sets) Tag(setText(s))]),
      ],
    ),
  );
}

/// The heart rate along the session, when the watch recorded it.
class HeartRateSection extends StatelessWidget {
  const HeartRateSection(this.detail, {super.key});
  final WorkoutDetail detail;

  @override
  Widget build(BuildContext context) {
    final average = detail.workout['avg_hr'], rate = detail.heartRate;
    if (average == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Pulso',
          aside: Text(
            '$average en promedio, ${detail.workout['max_hr']} máximo',
            style: TextStyle(color: context.skin.muted),
          ),
        ),
        if (rate.length > 2)
          Chart(
            [
              for (final h in _sample(rate, 60))
                ChartPoint('${((h[0] as num) / 60).round()} min', (h[1] as num).toDouble()),
            ],
            line: true,
            label: 'Pulso',
          ),
      ],
    );
  }

  /// At most so many points, evenly taken.
  static List _sample(List all, int most) => all.length <= most
      ? all
      : [for (var i = 0; i < most; i++) all[(i * (all.length - 1) / (most - 1)).round()]];
}
