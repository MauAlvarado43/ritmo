import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/stat_value.dart';
import '../../ui/widgets/surface_card.dart';
import 'bmi_scale.dart';
import 'body_summary.dart';

class BmiCard extends StatelessWidget {
  const BmiCard(this.index, {super.key});
  final double index;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: Text('IMC')),
            Text(index.toStringAsFixed(1), style: numStyle(26, color: context.skin.ink)),
          ],
        ),
        const SizedBox(height: 12),
        BmiScale(index),
        const SizedBox(height: 10),
        Text(
          'El IMC no distingue músculo de grasa. Mira también tu cintura y tu % de grasa.',
          style: TextStyle(fontSize: 14, color: context.skin.muted),
        ),
      ],
    ),
  );
}

/// Fat, lean mass and calories at rest, or what is missing to know them.
class CompositionCard extends StatelessWidget {
  const CompositionCard(this.body, {super.key});
  final BodySummary body;

  @override
  Widget build(BuildContext context) {
    final fat = body.fat, lean = body.lean, resting = body.resting, missing = body.missing;
    final stats = [
      if (fat != null) StatValue('${fat.toStringAsFixed(1)}%', 'grasa'),
      if (lean != null) StatValue('${lean.toStringAsFixed(1)} kg', 'masa magra'),
      if (resting != null) StatValue(number(resting.round()), 'kcal en reposo'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stats.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SurfaceCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final stat in stats) Expanded(child: stat)],
              ),
            ),
          ),
        if (body.weights.isNotEmpty && fat == null && missing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'Para estimar tu grasa falta: ${missing.join(', ')}.',
              style: TextStyle(color: context.skin.muted),
            ),
          ),
      ],
    );
  }
}
