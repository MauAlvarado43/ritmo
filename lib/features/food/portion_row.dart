import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';

/// A food within a meal, with half a portion more or less.
class PortionRow extends StatelessWidget {
  const PortionRow(this.item, {super.key, required this.onStep, this.compact = false});
  final Doc item;
  final ValueChanged<double> onStep;

  /// In a single line, without its calories.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin, quantity = item['quantity'] as num, name = '${item['name']}';
    final size = compact ? 20.0 : 24.0;
    return Row(
      children: [
        Expanded(
          child: compact
              ? Text('$name, ${item['portion']}')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      '${item['portion']} · ${number((item['kcal'] as num) * quantity)} kcal',
                      style: TextStyle(color: skin.muted),
                    ),
                  ],
                ),
        ),
        IconButton(
          tooltip: 'Menos $name',
          icon: Icon(quantity <= .5 ? Icons.delete_outline : Icons.remove, size: size),
          onPressed: () => onStep(-.5),
        ),
        SizedBox(
          width: 34,
          child: Text(
            trim(quantity),
            textAlign: TextAlign.center,
            style: numStyle(compact ? 18 : 20, color: skin.ink),
          ),
        ),
        IconButton(
          tooltip: 'Más $name',
          icon: Icon(Icons.add, size: size),
          onPressed: () => onStep(.5),
        ),
      ],
    );
  }
}
