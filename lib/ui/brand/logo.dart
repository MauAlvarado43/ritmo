import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../theme/num_style.dart';
import '../theme/skin.dart';

/// Three bars going up and a dot: the rhythm.
class Mark extends StatelessWidget {
  const Mark({super.key, this.size = 32, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size * .8), painter: _Mark(color ?? context.skin.accent));
}

class _Mark extends CustomPainter {
  _Mark(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size z) {
    c.scale(z.width / 100);
    final p = Paint()
      ..color = color
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    c
      ..drawLine(const Offset(14, 58), const Offset(14, 38), p)
      ..drawLine(const Offset(43, 58), const Offset(43, 20), p)
      ..drawLine(const Offset(72, 58), const Offset(72, 8), p)
      ..drawCircle(const Offset(82, 72), 7, p);
  }

  @override
  bool shouldRepaint(_Mark o) => o.color != color;
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 30});
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: Config.name,
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Mark(size: size),
          SizedBox(width: size * .35),
          Text(Config.name, style: numStyle(size, color: context.skin.ink)),
        ],
      ),
    ),
  );
}

class GymLogo extends StatelessWidget {
  const GymLogo({super.key, this.gym, this.height = 36, this.plate = false});
  final Map? gym;
  final double height;
  final bool plate;
  @override
  Widget build(BuildContext context) => Mark(size: height);
}
