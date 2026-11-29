import 'package:fitness_local_first/domain/chart_value.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/record_origin.dart';

const sleepQualities = [
  'Sin valorar',
  'Muy mal',
  'Mal',
  'Regular',
  'Bien',
  'Muy bien',
];

class SleepSession {
  const SleepSession({
    required this.id,
    required this.startMs,
    required this.endMs,
    required this.startOffset,
    required this.endOffset,
    required this.origin,
    this.quality,
    this.notes = '',
    this.stageCount,
    this.stages = const [],
  });
  final String id, notes;
  final int startMs, endMs, startOffset, endOffset;
  final int? quality, stageCount;
  final RecordOrigin origin;
  final List<SleepStage> stages;
  int get durationMs => endMs - startMs;
  DateTime get localStart => DateTime.fromMillisecondsSinceEpoch(
    startMs,
    isUtc: true,
  ).add(Duration(minutes: startOffset));
  DateTime get localEnd => DateTime.fromMillisecondsSinceEpoch(
    endMs,
    isUtc: true,
  ).add(Duration(minutes: endOffset));
  String get wakeDay => dateKey(localEnd);
}

/// Averages only recorded days and merges overlapping intervals per wake date.
class SleepSummary {
  SleepSummary(List<SleepSession> sessions) {
    final days = <String, List<SleepSession>>{};
    for (final s in sessions) {
      days.putIfAbsent(s.wakeDay, () => []).add(s);
    }
    final keys = days.keys.toList()..sort();
    for (final day in keys) {
      final intervals = days[day]!
        ..sort((a, b) => a.startMs.compareTo(b.startMs));
      durationByDay[day] = SleepNightSummary(intervals).durationMs;
    }
  }
  final Map<String, int> durationByDay = {};
  int? get averageMs => durationByDay.isEmpty
      ? null
      : durationByDay.values.fold(0, (n, v) => n + v) ~/ durationByDay.length;
  List<ChartValue> get chart => [
    for (final e in durationByDay.entries) ChartValue(e.key, e.value / 3600000),
  ];
}

enum SleepPhase {
  awake('Despierto'),
  rem('REM'),
  light('Ligero'),
  deep('Profundo'),
  sleeping('Dormido sin fase'),
  unknown('Sin clasificar');

  const SleepPhase(this.label);
  final String label;
  static SleepPhase fromHealthConnect(int type) => switch (type) {
    1 || 3 || 7 => awake,
    2 => sleeping,
    4 => light,
    5 => deep,
    6 => rem,
    _ => unknown,
  };
  bool get asleep =>
      this == rem || this == light || this == deep || this == sleeping;
}

class SleepStage {
  const SleepStage(this.startMs, this.endMs, this.phase);
  final int startMs, endMs;
  final SleepPhase phase;
  int get durationMs => endMs - startMs;
}

/// Union of recorded intervals. Missing/conflicting phases stay unknown.
class SleepNightSummary {
  SleepNightSummary(List<SleepSession> records) {
    final valid = records.where((r) => r.endMs > r.startMs).toList();
    final stages = <SleepStage>[];
    for (final r in valid) {
      for (final s in r.stages) {
        final a = s.startMs < r.startMs ? r.startMs : s.startMs;
        final b = s.endMs > r.endMs ? r.endMs : s.endMs;
        if (b > a) stages.add(SleepStage(a, b, s.phase));
      }
    }
    final edges = <int>{
      for (final r in valid) ...[r.startMs, r.endMs],
      for (final s in stages) ...[s.startMs, s.endMs],
    }.toList()..sort();
    for (var i = 1; i < edges.length; i++) {
      final a = edges[i - 1], b = edges[i];
      if (!valid.any((r) => r.startMs <= a && r.endMs >= b)) continue;
      final types =
          stages
              .where((s) => s.startMs <= a && s.endMs >= b)
              .map((s) => s.phase)
              .toSet()
            ..remove(SleepPhase.unknown);
      if (types.any(
        (p) =>
            p == SleepPhase.light ||
            p == SleepPhase.deep ||
            p == SleepPhase.rem,
      )) {
        types.remove(SleepPhase.sleeping);
      }
      final phase = types.length == 1 ? types.single : SleepPhase.unknown;
      if (segments.isNotEmpty &&
          segments.last.phase == phase &&
          segments.last.endMs == a) {
        final old = segments.removeLast();
        segments.add(SleepStage(old.startMs, b, phase));
      } else {
        segments.add(SleepStage(a, b, phase));
      }
      totals[phase] = totals[phase]! + b - a;
    }
    hasStages = stages.any((s) => s.phase != SleepPhase.unknown);
  }
  final List<SleepStage> segments = [];
  final Map<SleepPhase, int> totals = {for (final p in SleepPhase.values) p: 0};
  bool hasStages = false;
  int get totalMs => totals.values.fold(0, (a, b) => a + b);
  int get asleepMs =>
      totals.entries.where((e) => e.key.asleep).fold(0, (n, e) => n + e.value);
  int get durationMs => hasStages ? asleepMs : totalMs;
  bool get complete => totalMs > 0 && totals[SleepPhase.unknown] == 0;
  int? get asleepPercent =>
      complete ? (100 * asleepMs / totalMs).round() : null;
  int? get awakenings {
    if (!complete) return null;
    var n = 0;
    for (var i = 1; i < segments.length - 1; i++) {
      final s = segments[i], a = segments[i - 1], b = segments[i + 1];
      if (s.phase == SleepPhase.awake &&
          a.phase.asleep &&
          b.phase.asleep &&
          a.endMs == s.startMs &&
          s.endMs == b.startMs) {
        n++;
      }
    }
    return n;
  }

  int? get sleepStart =>
      segments.where((s) => s.phase.asleep).firstOrNull?.startMs;
  int? get sleepEnd => segments.where((s) => s.phase.asleep).lastOrNull?.endMs;
  int? phaseDuration(SleepPhase phase) {
    final specific =
        phase == SleepPhase.rem ||
        phase == SleepPhase.light ||
        phase == SleepPhase.deep;
    if (totals[phase] == 0 &&
        (!hasStages ||
            totals[SleepPhase.unknown]! > 0 ||
            (specific && totals[SleepPhase.sleeping]! > 0))) {
      return null;
    }
    return totals[phase];
  }
}
