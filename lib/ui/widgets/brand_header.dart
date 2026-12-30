import 'package:flutter/material.dart';

import '../theme/brand.dart';
import '../theme/skin.dart';
import 'stat_value.dart';

/// The top of a screen filled with the gym's color.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.children, this.top = 8, this.bottom = 22});
  final List<Widget> children;
  final double top, bottom;

  @override
  Widget build(BuildContext context) => BrandTop(
    child: Container(
      color: context.skin.brand,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + top, 20, bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    ),
  );
}

/// The figures that go in it, side by side.
class BrandStats extends StatelessWidget {
  const BrandStats(this.stats, {super.key});
  final List<(String value, String unit)> stats;

  @override
  Widget build(BuildContext context) {
    final color = context.skin.onBrand;
    return Row(
      children: [
        for (final (value, unit) in stats)
          Expanded(
            child: StatValue(value, unit, color: color, muted: color),
          ),
      ],
    );
  }
}
