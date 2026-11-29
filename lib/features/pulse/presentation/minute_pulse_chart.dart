import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fitness_local_first/features/pulse/domain/pulse_analysis.dart';
import 'package:fitness_local_first/ui/design.dart';

class MinutePulseChart extends StatefulWidget {
  const MinutePulseChart({super.key, required this.values});
  final List<PulseMinute> values;
  @override
  State<MinutePulseChart> createState() => _MinutePulseChartState();
}

class _MinutePulseChartState extends State<MinutePulseChart> {
  int? selected;
  @override
  Widget build(BuildContext context) {
    final values = widget.values;
    if (values.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text(
          'No hay lecturas reales de pulso para esta selección.',
          style: TextStyle(color: muted),
        ),
      );
    }
    final point =
        values[(selected ?? values.length - 1).clamp(0, values.length - 1)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Minuto ${point.minute + 1} · ${point.bpm.round()} lpm',
          style: const TextStyle(color: accent),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) => GestureDetector(
            onTapDown: (tap) {
              final target =
                  values.first.minute +
                  (tap.localPosition.dx / c.maxWidth).clamp(0, 1) *
                      (values.last.minute - values.first.minute);
              var i = 0;
              for (var k = 1; k < values.length; k++) {
                if ((values[k].minute - target).abs() <
                    (values[i].minute - target).abs()) {
                  i = k;
                }
              }
              setState(() => selected = i);
            },
            child: Semantics(
              label: values
                  .map((v) => 'Minuto ${v.minute + 1}: ${v.bpm.round()} lpm')
                  .join(', '),
              child: SizedBox(
                height: 145,
                child: CustomPaint(painter: _MinutePainter(values)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'min. ${values.first.minute + 1}',
              style: const TextStyle(fontSize: 10, color: muted),
            ),
            Text(
              'min. ${values.last.minute + 1}',
              style: const TextStyle(fontSize: 10, color: muted),
            ),
          ],
        ),
      ],
    );
  }
}

class _MinutePainter extends CustomPainter {
  _MinutePainter(this.values);
  final List<PulseMinute> values;
  @override
  void paint(Canvas canvas, Size size) {
    final lo = values.map((p) => p.bpm).reduce(min) - 5,
        hi = values.map((p) => p.bpm).reduce(max) + 5;
    final first = values.first.minute,
        span = max(1, values.last.minute - first);
    final path = Path();
    for (var i = 0; i < 3; i++) {
      final y = 10 + (size.height - 20) * i / 2;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()..color = muted.withValues(alpha: .12),
      );
    }
    for (var i = 0; i < values.length; i++) {
      final p = values[i];
      final x = values.length == 1
              ? size.width / 2
              : (p.minute - first) / span * size.width,
          y = 10 + (1 - (p.bpm - lo) / (hi - lo)) * (size.height - 20);
      if (i == 0 || p.minute - values[i - 1].minute > 1) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = accent);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = accent
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_MinutePainter old) => old.values != values;
}
