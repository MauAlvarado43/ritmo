import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../domain/nutrition.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/rows.dart';
import 'macro_line.dart';

/// A diet to read: its targets and what each meal has.
class DietMeals extends StatelessWidget {
  const DietMeals(this.d, {super.key});
  final Doc d;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('${number(d['kcal'])} kcal', style: numStyle(34, color: context.skin.ink)),
      const SizedBox(height: 4),
      MacroLine(macrosOf(d)),
      if ('${d['notes'] ?? ''}'.isNotEmpty)
        Padding(padding: const EdgeInsets.only(top: 8), child: Text('${d['notes']}')),
      const SizedBox(height: 8),
      for (final m in d['meals'] as List)
        Builder(
          builder: (_) {
            final t = sumFoods(m['items']);
            return ListRow(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${m['name']}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              TextSpan(
                                text: '  ${m['time']}',
                                style: TextStyle(color: context.skin.muted),
                              ),
                            ],
                          ),
                        ),
                        for (final f in m['items'])
                          Text(
                            '${(f['quantity'] as num) == 1 ? '' : '${trim(f['quantity'])} × '}${f['name']}, ${f['portion']}',
                            style: TextStyle(color: context.skin.muted),
                          ),
                        MacroLine(t),
                      ],
                    ),
                  ),
                  Text(number(t.kcal), style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            );
          },
        ),
    ],
  );
}
