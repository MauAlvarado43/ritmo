import 'dart:math';

import 'package:flutter/material.dart';

import '../../ui/theme/skin.dart';

/// The shape of the way, without a map: no address goes out to anyone.
class RouteShape extends StatelessWidget {
  const RouteShape(this.route, {super.key});
  final List route;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Recorrido',
    child: CustomPaint(
      size: Size.infinite,
      painter: _RoutePainter(route, route.length, context.skin),
    ),
  );
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.r, this.n, this.s);
  final List r;
  final int n;
  final Skin s;
  @override
  void paint(Canvas c, Size z) {
    final k = cos((r.first[0] as num) * pi / 180),
        xs = r.map((p) => (p[1] as num) * k),
        ys = r.map((p) => -(p[0] as num).toDouble()),
        x0 = xs.reduce(min),
        y0 = ys.reduce(min),
        w = max(1e-6, xs.reduce(max) - x0),
        h = max(1e-6, ys.reduce(max) - y0),
        f = min((z.width - 24) / w, (z.height - 24) / h);
    Offset at(p) => Offset(
      (z.width - w * f) / 2 + ((p[1] as num) * k - x0) * f,
      (z.height - h * f) / 2 + (-(p[0] as num) - y0) * f,
    );
    final path = Path()..moveTo(at(r.first).dx, at(r.first).dy);
    for (final p in r.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    c
      ..drawPath(
        path,
        Paint()
          ..color = s.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(at(r.first), 7, Paint()..color = s.ink)
      ..drawCircle(at(r.last), 7, Paint()..color = s.ink)
      ..drawCircle(at(r.last), 3.5, Paint()..color = s.bg);
  }

  @override
  bool shouldRepaint(_RoutePainter o) => o.n != n || o.s != s;
}
