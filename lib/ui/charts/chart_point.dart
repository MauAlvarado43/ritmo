class ChartPoint {
  const ChartPoint(this.x, this.y, {this.full});

  /// Under the axis.
  final String x;
  final double y;

  /// When it is read, if it is not the same as `x`.
  final String? full;
}
