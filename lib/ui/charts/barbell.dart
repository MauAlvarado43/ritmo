import 'package:flutter/material.dart';

import '../../domain/plates.dart';
import '../theme/skin.dart';

/// The bar with the plates that go on each side, in their colors and with their numbers written below.
class Barbell extends StatelessWidget {
  const Barbell(this.lb, {super.key});
  final num lb;
  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: platesText(lb),
    child: AspectRatio(
      aspectRatio: 360 / 84,
      child: TweenAnimationBuilder(
        key: ValueKey(lb),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (_, k, _) => CustomPaint(painter: _BarbellPainter(perSide(lb), k, context.skin)),
      ),
    ),
  );
}

class _BarbellPainter extends CustomPainter {
  _BarbellPainter(this.p, this.k, this.s);
  final List<double> p;
  final double k;
  final Skin s;
  static final h = {45.0: 76.0, 35.0: 66.0, 25.0: 56.0, 10.0: 42.0, 5.0: 32.0, 2.5: 24.0},
      w = {45.0: 15.0, 35.0: 13.0, 25.0: 11.0, 10.0: 9.0, 5.0: 7.0, 2.5: 6.0};
  Color color(double d) => switch (d) {
    45 => s.dark ? const Color(0xFF3E74D6) : const Color(0xFF2458B8),
    35 => const Color(0xFFE6B012),
    25 => s.dark ? const Color(0xFF36A066) : const Color(0xFF2B8552),
    10 => s.dark ? const Color(0xFFD9DCDF) : const Color(0xFFB9BDC2),
    _ => s.dark ? const Color(0xFF6A6F75) : const Color(0xFF15171A),
  };
  @override
  void paint(Canvas c, Size z) {
    c.scale(z.width / 360);
    final iron = Paint()..color = const Color(0xFF8C9197);
    void box(double x, double y, double w, double h, Paint p, [double r = 2]) =>
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)), p);
    box(8, 38, 344, 8, iron);
    for (final side in [-1, 1]) {
      box(side > 0 ? 250 : 98, 33, 12, 18, iron, 1.5);
      var x = side > 0 ? 264.0 : 96.0;
      for (final (i, d) in p.indexed) {
        final slide = i == p.length - 1 ? (1 - k) * 60 * side : 0.0;
        box(
          (side > 0 ? x : x - w[d]!) + slide,
          42 - h[d]! / 2,
          w[d]!,
          h[d]!,
          Paint()..color = color(d),
        );
        x += side * (w[d]! + 1.5);
      }
    }
  }

  @override
  bool shouldRepaint(_BarbellPainter o) => o.k != k || o.p.length != p.length || o.s != s;
}
