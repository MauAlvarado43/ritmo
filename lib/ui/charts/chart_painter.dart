import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../theme/skin.dart';
import 'chart_layout.dart';
import 'chart_point.dart';

class ChartPainter extends CustomPainter {
  ChartPainter(
    this.data, {
    required this.line,
    required this.goal,
    required this.on,
    required this.grown,
    required this.skin,
    required this.format,
    required this.scale,
  });
  final List<ChartPoint> data;
  final bool line;
  final double? goal;

  /// The value being read.
  final int? on;

  /// How far the entry animation goes, up to 1.
  final double grown;
  final Skin skin;
  final String Function(double) format;
  final TextScaler scale;

  @override
  void paint(Canvas canvas, Size size) {
    final at = ChartLayout(data, line: line, goal: goal, width: size.width, height: size.height);
    _grid(canvas, at);
    line ? _line(canvas, at) : _columns(canvas, at);
    if (goal != null) _goal(canvas, at);
    if (on != null) _reading(canvas, at, on!);
  }

  void _grid(Canvas canvas, ChartLayout at) {
    final paint = Paint()..color = skin.line;
    for (final v in at.ticks) {
      final y = at.y(v);
      canvas.drawLine(Offset(ChartLayout.left, y), Offset(at.width - ChartLayout.right, y), paint);
      final text = at.high >= 10000 && v != 0 ? '${number(v / 1000, 1)}K' : number(v, 1);
      _text(canvas, text, Offset(ChartLayout.left - 6, y - 9), align: 1);
    }
    final last = data.length - 1;
    for (var i = last; i >= 0; i -= at.labelEvery) {
      final align = !line
          ? .5
          : i == last
          ? 1.0
          : i == 0
          ? 0.0
          : .5;
      _text(canvas, data[i].x, Offset(at.x(i), at.height - 18), align: align);
    }
  }

  void _line(Canvas canvas, ChartLayout at) {
    final path = Path()..moveTo(at.x(0), at.y(data.first.y));
    for (var i = 1; i < data.length; i++) {
      path.lineTo(at.x(i), at.y(data[i].y));
    }
    final stroke = Paint()
      ..color = skin.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    for (final part in path.computeMetrics()) {
      canvas.drawPath(part.extractPath(0, part.length * grown), stroke);
    }
    if (grown <= .95) return;
    final now = Offset(at.x(data.length - 1), at.y(data.last.y));
    canvas
      ..drawCircle(now, 6, Paint()..color = skin.bg)
      ..drawCircle(now, 4.5, Paint()..color = skin.accent);
  }

  void _columns(Canvas canvas, ChartLayout at) {
    final width = min(26.0, max(2.0, at.slot - (at.slot > 8 ? 6 : 2)));
    const round = Radius.circular(2.5);
    for (final (i, point) in data.indexed) {
      if (point.y <= 0) continue;
      final top = at.y(at.low + (point.y - at.low) * grown), x = at.x(i);
      final color = on == i
          ? skin.ink
          : i == data.length - 1
          ? skin.accent
          : skin.bar;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(x - width / 2, top, x + width / 2, at.y(at.low)),
          topLeft: round,
          topRight: round,
        ),
        Paint()..color = color,
      );
    }
  }

  void _goal(Canvas canvas, ChartLayout at) {
    final y = at.y(goal!), end = at.width - ChartLayout.right;
    final paint = Paint()
      ..color = skin.muted
      ..strokeWidth = 1.5;
    for (var x = ChartLayout.left; x < end; x += 10) {
      canvas.drawLine(Offset(x, y), Offset(min(x + 6, end), y), paint);
    }
    if (on == null) {
      _text(
        canvas,
        'Meta ${format(goal!)}',
        Offset(end, y - 20),
        color: skin.ink,
        align: 1,
        box: skin.bg,
      );
    }
  }

  void _reading(Canvas canvas, ChartLayout at, int i) {
    final point = data[i], x = at.x(i);
    if (line) {
      canvas
        ..drawLine(
          Offset(x, ChartLayout.top),
          Offset(x, ChartLayout.top + at.innerHeight),
          Paint()..color = skin.muted,
        )
        ..drawCircle(Offset(x, at.y(point.y)), 4, Paint()..color = skin.ink);
    }
    _text(
      canvas,
      '${format(point.y)}  ${point.full ?? point.x}',
      Offset(x, 0),
      color: skin.bg,
      align: .5,
      bold: true,
      box: skin.ink,
      limit: at.width,
    );
  }

  /// `align` goes from 0, to the right of the point, to 1, to its left.
  void _text(
    Canvas canvas,
    String text,
    Offset at, {
    Color? color,
    double align = 0,
    bool bold = false,
    Color? box,
    double? limit,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Barlow',
          fontSize: 13,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          color: color ?? skin.muted,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scale.clamp(maxScaleFactor: 1.2),
    )..layout();
    var x = at.dx - painter.width * align;
    if (limit != null) x = x.clamp(0, limit - painter.width);
    if (box != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 7, at.dy - 2, painter.width + 14, painter.height + 4),
          const Radius.circular(4),
        ),
        Paint()..color = box,
      );
    }
    painter.paint(canvas, Offset(x, at.dy));
  }

  @override
  bool shouldRepaint(ChartPainter old) =>
      old.on != on || old.grown != grown || old.data != data || old.skin != skin;
}
