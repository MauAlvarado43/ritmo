import 'dart:math';

import 'chart_point.dart';

/// Where each value of a chart goes: the scale, with round steps, and the slots.
class ChartLayout {
  ChartLayout(this.data, {required this.line, this.goal, required this.width, this.height = 170}) {
    final values = data.map((p) => p.y);
    final least = line ? min(values.reduce(min), goal ?? double.infinity) : 0.0,
        most = max(values.reduce(max), goal ?? 0);
    final raw = (most == least ? 1 : most - least) / 3, power = pow(10, (log(raw) / ln10).floor());
    step = [1, 2, 2.5, 5, 10].map((m) => m * power).firstWhere((v) => v >= raw).toDouble();
    low = (least / step).floor() * step;
    final top = (most / step).ceil() * step;
    high = top <= low ? low + step : top;
  }
  static const left = 38.0, right = 8.0, top = 22.0, bottom = 22.0;

  final List<ChartPoint> data;
  final bool line;
  final double? goal;
  final double width, height;

  /// The ends of the scale and the distance between its lines.
  late final double low, high, step;

  double get innerWidth => width - left - right;
  double get innerHeight => height - top - bottom;
  double get slot => innerWidth / data.length;

  double y(double value) => top + innerHeight - (value - low) / (high - low) * innerHeight;
  double x(int i) => !line
      ? left + slot * (i + .5)
      : left + (data.length < 2 ? innerWidth / 2 : i * innerWidth / (data.length - 1));

  /// Which value is under the finger.
  int nearest(double dx) {
    final part = (dx - left) / innerWidth;
    final i = line ? (part * (data.length - 1)).round() : (part * data.length).floor();
    return i.clamp(0, data.length - 1);
  }

  Iterable<double> get ticks sync* {
    for (var v = low; v <= high + 1e-9; v += step) {
      yield v;
    }
  }

  /// Every how many values there is room for a label.
  int get labelEvery => max(1, (data.length / max(2, (innerWidth / 58).floor())).ceil());
}
