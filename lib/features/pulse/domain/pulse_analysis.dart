import 'package:fitness_local_first/data/app_database.dart';

class PulseMinute {
  const PulseMinute(this.minute, this.bpm);
  final int minute;
  final double bpm;
}

List<PulseMinute> pulseByMinute(List<HeartSample> records, int startedAtMs) {
  final groups = <int, List<int>>{};
  for (final s in records) {
    if (s.simulated || s.measuredAtMs < startedAtMs) continue;
    groups
        .putIfAbsent((s.measuredAtMs - startedAtMs) ~/ 60000, () => [])
        .add(s.bpmMilli);
  }
  final keys = groups.keys.toList()..sort();
  return [
    for (final k in keys)
      PulseMinute(
        k,
        groups[k]!.fold(0, (n, v) => n + v) / groups[k]!.length / 1000,
      ),
  ];
}

List<HeartSample> pulseForExercise(
  List<HeartSample> records,
  List<dynamic> windows,
  String id,
) => records
    .where(
      (s) =>
          !s.simulated &&
          windows.any((raw) {
            final w = raw as Map;
            return w['exerciseId'] == id &&
                s.measuredAtMs >= (w['startMs'] as int) &&
                (w['endMs'] == null || s.measuredAtMs < (w['endMs'] as int));
          }),
    )
    .toList();
