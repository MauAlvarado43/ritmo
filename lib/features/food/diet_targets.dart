import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../ui/theme/skin.dart';

/// The four targets of the day. An empty one shows what the meals add up to.
class DietTargets extends StatelessWidget {
  const DietTargets(this.fields, {super.key, required this.total});
  final Map<String, TextEditingController> fields;
  final Doc total;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (key, name) in const [
        ('kcal', 'kcal'),
        ('protein', 'Prot (g)'),
        ('carbs', 'Carb (g)'),
        ('fat', 'Grasa (g)'),
      ])
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontSize: 14, color: context.skin.muted)),
                const SizedBox(height: 3),
                TextField(
                  controller: fields[key],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(hintText: total[key] > 0 ? number(total[key]) : null),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
