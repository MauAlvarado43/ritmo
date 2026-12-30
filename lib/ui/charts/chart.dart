import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../theme/skin.dart';
import 'chart_layout.dart';
import 'chart_painter.dart';
import 'chart_point.dart';

export 'chart_point.dart';

/// One series, as columns or a line: everything gray except the current value. Touch it to read a value.
class Chart extends StatefulWidget {
  const Chart(
    this.data, {
    super.key,
    this.line = false,
    this.height = 170,
    this.goal,
    required this.label,
    this.format,
  });
  final List<ChartPoint> data;
  final bool line;
  final double height;
  final double? goal;
  final String label;
  final String Function(double)? format;
  @override
  State<Chart> createState() => _ChartState();
}

class _ChartState extends State<Chart> {
  /// The value being read.
  int? on;
  String f(double v) => widget.format?.call(v) ?? number(v, 1);
  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) return const SizedBox.shrink();
    final s = context.skin, d = widget.data;
    return Semantics(
      image: true,
      label: '${widget.label}: ${d.map((p) => '${p.full ?? p.x} ${f(p.y)}').join(', ')}',
      child: LayoutBuilder(
        builder: (_, c) {
          final w = c.maxWidth;
          void touch(Offset at) => setState(
            () =>
                on = ChartLayout(d, line: widget.line, goal: widget.goal, width: w).nearest(at.dx),
          );

          return GestureDetector(
            onTapDown: (e) => touch(e.localPosition),
            onHorizontalDragStart: (e) => touch(e.localPosition),
            onHorizontalDragUpdate: (e) => touch(e.localPosition),
            onHorizontalDragEnd: (_) => setState(() => on = null),
            onTapUp: (_) => Future.delayed(const Duration(seconds: 2), () {
              if (mounted) setState(() => on = null);
            }),
            child: TweenAnimationBuilder(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 550),
              curve: Curves.easeOutCubic,
              builder: (_, k, _) => CustomPaint(
                size: Size(w, widget.height),
                painter: ChartPainter(
                  d,
                  line: widget.line,
                  goal: widget.goal,
                  on: on,
                  grown: k,
                  skin: s,
                  format: f,
                  scale: MediaQuery.textScalerOf(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
