import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/nutrition.dart';
import '../../ui/theme/skin.dart';

/// Protein, carbohydrates and fat in one line.
class MacroLine extends StatelessWidget {
  const MacroLine(this.t, {super.key});
  final Macros t;
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: const TextStyle(fontSize: 14),
      children: [
        for (final (v, n) in [(t.protein, 'prot'), (t.carbs, 'carb'), (t.fat, 'grasa')]) ...[
          TextSpan(
            text: '${number(v)} g',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: ' $n   ',
            style: TextStyle(color: context.skin.muted),
          ),
        ],
      ],
    ),
  );
}
