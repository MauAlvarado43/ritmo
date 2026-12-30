import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../theme/skin.dart';

const stages = {
  'awake': ('Despierto', 0),
  'rem': ('REM', 1),
  'light': ('Ligero', 2),
  'deep': ('Profundo', 3),
};

Color stageColor(String k, Skin s) => switch (k) {
  'awake' => s.danger,
  'rem' => s.dark ? const Color(0xFFB9D0F2) : const Color(0xFFA9C4EC),
  'light' => s.dark ? const Color(0xFF7AA2E0) : const Color(0xFF5584CC),
  _ => s.dark ? const Color(0xFF4A72B8) : const Color(0xFF234A8F),
};

/// A night by stages: the deeper the sleep, the lower and darker.
class NightChart extends StatelessWidget {
  const NightChart(this.data, {super.key, this.height = 84, this.legend = false});
  final List data;
  final double height;
  final bool legend;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomPaint(size: Size(double.infinity, height), painter: _NightPainter(data, context.skin)),
      if (legend)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              for (final MapEntry(:key, :value) in stages.entries)
                if (data.any((d) => d[0] == key))
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 10, height: 10, color: stageColor(key, context.skin)),
                      const SizedBox(width: 6),
                      Text('${value.$1} '),
                      Text(
                        duration(
                          data
                                  .where((d) => d[0] == key)
                                  .fold<int>(0, (a, d) => a + (d[1] as num).toInt()) *
                              60,
                        ),
                        style: TextStyle(color: context.skin.muted),
                      ),
                    ],
                  ),
            ],
          ),
        ),
    ],
  );
}

class _NightPainter extends CustomPainter {
  _NightPainter(this.d, this.s);
  final List d;
  final Skin s;
  @override
  void paint(Canvas c, Size z) {
    final total = d.fold<num>(0, (a, x) => a + x[1]), row = z.height / 4;
    if (total == 0) return;
    var x = 0.0;
    for (final i in d) {
      final w = i[1] / total * z.width;
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, (stages[i[0]]?.$2 ?? 2) * row + 3, max(1.5, w - 1.2), row - 6),
          const Radius.circular(1.5),
        ),
        Paint()..color = stageColor('${i[0]}', s),
      );
      x += w;
    }
  }

  @override
  bool shouldRepaint(_NightPainter o) => o.d != d || o.s != s;
}
