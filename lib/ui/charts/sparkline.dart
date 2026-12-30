import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/skin.dart';

class Sparkline extends StatelessWidget {
  const Sparkline(this.data, {super.key, this.width = 84, this.height = 28});
  final List<double> data;
  final double width, height;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size(width, height), painter: _SparklinePainter(data, context.skin)),
  );
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.d, this.s);
  final List<double> d;
  final Skin s;
  @override
  void paint(Canvas c, Size z) {
    if (d.length < 2) return;
    final lo = d.reduce(min), hi = d.reduce(max);
    Offset at(int i) => Offset(
      2 + i * (z.width - 8) / (d.length - 1),
      z.height - 4 - (d[i] - lo) / (hi == lo ? 1 : hi - lo) * (z.height - 8),
    );
    final p = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < d.length; i++) {
      p.lineTo(at(i).dx, at(i).dy);
    }
    c
      ..drawPath(
        p,
        Paint()
          ..color = s.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(at(d.length - 1), 3, Paint()..color = s.accent);
  }

  @override
  bool shouldRepaint(_SparklinePainter o) => o.d != d || o.s != s;
}
