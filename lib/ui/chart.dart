import 'dart:math';

import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/chart_value.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/ui/design.dart';

class RecordChart extends StatefulWidget {
  const RecordChart({
    super.key,
    required this.values,
    required this.unit,
    this.color = primary,
    this.line = false,
  });
  final List<ChartValue> values;
  final String unit;
  final Color color;
  final bool line;
  @override
  State<RecordChart> createState() => _RecordChartState();
}

class _RecordChartState extends State<RecordChart> {
  int? selected;
  @override
  void didUpdateWidget(RecordChart old) {
    super.didUpdateWidget(old);
    if (selected != null && selected! >= widget.values.length) selected = null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.values.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 30),
        child: Text(
          'Aún no hay registros para este período.',
          style: TextStyle(color: muted),
        ),
      );
    }
    final index = selected ?? widget.values.length - 1;
    final point = widget.values[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${dayLabel(point.day)} · ${point.value.toStringAsFixed(point.value % 1 == 0 ? 0 : 1)} ${widget.unit}',
          style: TextStyle(
            color: widget.color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          label: widget.values
              .map((v) => '${v.day}: ${v.value} ${widget.unit}')
              .join(', '),
          child: GestureDetector(
            onTapDown: (tap) {
              final box = context.findRenderObject() as RenderBox;
              final left = 32.0, usable = box.size.width - left - 8;
              final frac = ((tap.localPosition.dx - left) / usable).clamp(
                0.0,
                1.0,
              );
              final first = parseDay(widget.values.first.day);
              final span = parseDay(widget.values.last.day)
                  .difference(first)
                  .inDays;
              final target =
                  frac * (widget.line ? span : span + 1) -
                  (widget.line ? 0 : .5);
              var nearest = 0;
              for (var i = 1; i < widget.values.length; i++) {
                if ((parseDay(widget.values[i].day).difference(first).inDays -
                            target)
                        .abs() <
                    (parseDay(widget.values[nearest].day)
                                .difference(first)
                                .inDays -
                            target)
                        .abs()) {
                  nearest = i;
                }
              }
              setState(() => selected = nearest);
            },
            child: SizedBox(
              height: 165,
              child: CustomPaint(
                painter: _Chart(
                  widget.values,
                  widget.color,
                  widget.line,
                  index,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              dayLabel(widget.values.first.day),
              style: const TextStyle(fontSize: 10, color: muted),
            ),
            Text(
              dayLabel(widget.values.last.day),
              style: const TextStyle(fontSize: 10, color: muted),
            ),
          ],
        ),
      ],
    );
  }
}

class _Chart extends CustomPainter {
  _Chart(this.values, this.color, this.line, this.selected);
  final List<ChartValue> values;
  final Color color;
  final bool line;
  final int selected;
  @override
  void paint(Canvas c, Size size) {
    final maxV = max(1.0, values.map((v) => v.value).reduce(max)) * 1.15;
    const left = 32.0, top = 12.0;
    final width = size.width - left - 8, height = size.height - top - 8;
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: .08)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = top + height * i / 3;
      c.drawLine(Offset(left, y), Offset(size.width, y), grid);
      final label = TextPainter(
        text: TextSpan(
          text: (maxV * (1 - i / 3)).toStringAsFixed(maxV < 3 ? 1 : 0),
          style: const TextStyle(fontSize: 9, color: muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 29);
      label.paint(c, Offset(0, y - 5));
    }
    final points = <Offset>[];
    final first = parseDay(values.first.day),
        daySpan = parseDay(values.last.day).difference(first).inDays,
        span = max(1, daySpan),
        barWidth = min(12.0, width / (daySpan + 1) * .32);
    for (var i = 0; i < values.length; i++) {
      final x = line
          ? left +
                (values.length == 1
                    ? width / 2
                    : parseDay(values[i].day).difference(first).inDays /
                          span *
                          width)
          : left +
                (parseDay(values[i].day).difference(first).inDays + .5) *
                    width /
                    (daySpan + 1);
      final y = top + height * (1 - values[i].value / maxV);
      points.add(Offset(x, y));
      if (!line) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(x - barWidth, y, x + barWidth, top + height),
            const Radius.circular(4),
          ),
          Paint()..color = color.withValues(alpha: i == selected ? 1 : .35),
        );
      }
    }
    if (line) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        final p = points[i];
        if (parseDay(values[i].day)
                .difference(parseDay(values[i - 1].day))
                .inDays >
            1) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      c.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
      for (var i = 0; i < points.length; i++) {
        c.drawCircle(points[i], i == selected ? 5 : 3, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(_Chart old) =>
      values != old.values ||
      selected != old.selected ||
      line != old.line ||
      color != old.color;
}
