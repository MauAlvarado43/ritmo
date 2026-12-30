import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/nutrition.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/progress_bar.dart';
import '../profile/goals_screen.dart';

/// Calories and macros of the day against their targets.
class EatenSummary extends LiveWidget {
  const EatenSummary(this.eaten, {super.key});
  final Macros eaten;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin, goals = store.goals;
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(number(eaten.kcal), style: numStyle(52, color: skin.ink)),
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 7),
              child: Text('de ${number(goals['kcal'])} kcal', style: TextStyle(color: skin.muted)),
            ),
            const Spacer(),
            LinkButton('Metas', Icons.tune, () => push(context, const GoalsScreen())),
          ],
        ),
        const SizedBox(height: 8),
        ProgressBar(eaten.kcal / (goals['kcal'] as num), height: 8),
        const SizedBox(height: 14),
        Row(
          children: [
            _Macro('Proteína', eaten.protein, goals['protein']),
            _Macro('Carbohidratos', eaten.carbs, goals['carbs']),
            _Macro('Grasa', eaten.fat, goals['fat']),
          ],
        ),
      ],
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro(this.name, this.grams, this.goal);
  final String name;
  final double grams;
  final num goal;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: skin.muted),
            ),
            FittedBox(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: number(grams),
                      style: numStyle(24, color: skin.ink),
                    ),
                    TextSpan(
                      text: ' / ${number(goal)} g',
                      style: TextStyle(fontSize: 14, color: skin.muted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            ProgressBar(grams / (goal == 0 ? 1 : goal)),
          ],
        ),
      ),
    );
  }
}
