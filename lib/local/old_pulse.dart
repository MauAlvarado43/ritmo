import '../domain/doc.dart';
import 'old_tables.dart';

/// The heart rate the watch measured, which was kept apart from what one was doing.
class OldPulse {
  OldPulse(this._windows, this._beats);

  static Future<OldPulse> read(OldTables old) async => OldPulse(
    await old.all('pulse_windows'),
    await old.all('heart_samples', by: 'measured_at_ms'),
  );

  final List<Row> _windows, _beats;

  /// The readings taken during a session or a run: average, highest and one every five seconds.
  Doc during(Object? id, DateTime start) {
    final mine = [
      for (final w in _windows)
        if (w['activity_id'] == id) (whole(w['start_at_ms'])!, whole(w['end_at_ms'])),
    ];
    final all = <int>[], series = <List<int>>[];
    for (final beat in _beats) {
      final at = whole(beat['measured_at_ms'])!, bpm = thousandths(beat['bpm_milli']).round();
      final real = beat['simulated'] != 1 && bpm >= 25 && bpm <= 250;
      if (!real || !mine.any((w) => at >= w.$1 && at <= (w.$2 ?? at))) continue;
      all.add(bpm);
      final second = (at - start.millisecondsSinceEpoch) ~/ 1000;
      if (second >= 0 && (series.isEmpty || second >= series.last[0] + 5)) {
        series.add([second, bpm]);
      }
    }
    if (all.isEmpty) return const {};
    return {
      'avg_hr': (all.reduce((a, b) => a + b) / all.length).round(),
      'max_hr': all.reduce((a, b) => a > b ? a : b),
      'hr': series,
    };
  }
}
