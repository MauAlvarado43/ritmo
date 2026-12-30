import 'package:flutter/material.dart';

import '../theme/num_style.dart';
import '../theme/skin.dart';

/// A number with its unit, as in «90 lb».
class StatValue extends StatelessWidget {
  const StatValue(this.value, this.unit, {super.key, this.size = 28, this.color, this.muted});
  final String value, unit;
  final double size;
  final Color? color, muted;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(value, style: numStyle(size, color: color ?? context.skin.ink)),
      ),
      Text(unit, style: TextStyle(fontSize: 14, color: muted ?? context.skin.muted)),
    ],
  );
}
