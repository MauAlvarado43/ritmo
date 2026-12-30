import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/theme/skin.dart';

/// Where the value falls between 15 and 40, with the usual limits.
class BmiScale extends StatelessWidget {
  const BmiScale(this.v, {super.key});
  final double v;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      double x(double n) => ((n - 15) / 25).clamp(0, 1) * c.maxWidth;
      final k = context.skin;
      return SizedBox(
        height: 38,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 5,
              left: 0,
              right: 0,
              child: Container(
                height: 8,
                decoration: BoxDecoration(color: k.line, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Positioned(
              top: 5,
              left: x(18.5),
              width: x(25) - x(18.5),
              child: Container(height: 8, color: k.ink),
            ),
            Positioned(
              top: 0,
              left: x(v) - 2,
              child: Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(color: k.accent, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            for (final n in [18.5, 25.0, 30.0])
              Positioned(
                top: 19,
                left: x(n) - 14,
                width: 28,
                child: Text(
                  trim(n),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: k.muted),
                ),
              ),
          ],
        ),
      );
    },
  );
}
