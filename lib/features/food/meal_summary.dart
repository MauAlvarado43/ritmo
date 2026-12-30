import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../domain/nutrition.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import 'macro_line.dart';
import 'meal_form.dart';

/// The name of a meal, its hour, its foods and its macros.
class MealSummary extends StatelessWidget {
  const MealSummary(this.name, this.time, this.items, this.t, {super.key});
  final String name, time;
  final List items;
  final Macros t;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(
              text: '  $time',
              style: TextStyle(color: context.skin.muted),
            ),
          ],
        ),
      ),
      if (items.isNotEmpty)
        Text(items.map((f) => f['name']).join(', '), style: TextStyle(color: context.skin.muted)),
      MacroLine(t),
    ],
  );
}

/// A logged meal. Opens to correct it.
class MealRow extends StatelessWidget {
  const MealRow(this.meal, {super.key, required this.day});
  final Doc meal;
  final DateTime day;

  @override
  Widget build(BuildContext context) => ListRow(
    onTap: () => push(context, MealForm(day: day, of: meal)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MealSummary('${meal['name']}', '${meal['time']}', meal['items'], macrosOf(meal)),
        ),
        Text(number(meal['kcal']), style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
