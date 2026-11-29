import 'package:flutter/material.dart';

import 'package:fitness_local_first/ui/palette.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 38});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: primary,
      borderRadius: BorderRadius.circular(size * .29),
    ),
    child: CustomPaint(painter: _Mark()),
  );
}

class _Mark extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = background
      ..strokeWidth = size.width * .09
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    canvas.drawLine(Offset(w * .27, w * .66), Offset(w * .27, w * .47), p);
    canvas.drawLine(Offset(w * .47, w * .66), Offset(w * .47, w * .31), p);
    canvas.drawLine(Offset(w * .67, w * .66), Offset(w * .67, w * .2), p);
    canvas.drawCircle(Offset(w * .73, w * .76), w * .05, p);
  }

  @override
  bool shouldRepaint(_Mark oldDelegate) => false;
}
