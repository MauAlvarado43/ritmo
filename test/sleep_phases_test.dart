import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/domain/record_origin.dart';

const m = 60000;
SleepSession night(
  List<SleepStage> stages, {
  int start = 0,
  int end = 10 * m,
}) => SleepSession(
  id: 'test',
  startMs: start,
  endMs: end,
  startOffset: 0,
  endOffset: 0,
  origin: RecordOrigin.samsung,
  stages: stages,
);
void main() {
  const phases = [
    SleepStage(0, m, SleepPhase.awake),
    SleepStage(m, 3 * m, SleepPhase.light),
    SleepStage(3 * m, 5 * m, SleepPhase.deep),
    SleepStage(5 * m, 6 * m, SleepPhase.awake),
    SleepStage(6 * m, 9 * m, SleepPhase.rem),
    SleepStage(9 * m, 10 * m, SleepPhase.awake),
  ];
  test(
    'real phase times exclude awake and count only intermediate awakenings',
    () {
      final s = SleepNightSummary([night(phases)]);
      expect(s.asleepMs, 7 * m);
      expect(s.totalMs, 10 * m);
      expect(s.asleepPercent, 70);
      expect(s.awakenings, 1);
      expect(s.sleepStart, m);
      expect(s.sleepEnd, 9 * m);
      expect(s.totals.values.reduce((a, b) => a + b), s.totalMs);
    },
  );
  test('duplicate intervals do not double-count phase times', () {
    final s = SleepNightSummary([night(phases), night(phases)]);
    expect(s.asleepMs, 7 * m);
    expect(s.totals[SleepPhase.awake], 3 * m);
  });
  test('older records retain their duration without inventing stages', () {
    final s = SleepNightSummary([night([])]);
    expect(s.durationMs, 10 * m);
    expect(s.asleepMs, 0);
    expect(s.hasStages, false);
    expect(s.phaseDuration(SleepPhase.rem), null);
    expect(s.awakenings, null);
  });
  test('partial phases keep gaps unknown and derived values unavailable', () {
    final s = SleepNightSummary([night(phases.take(2).toList())]);
    expect(s.totals[SleepPhase.unknown], 7 * m);
    expect(s.durationMs, 2 * m);
    expect(s.asleepPercent, null);
    expect(s.awakenings, null);
    expect(s.phaseDuration(SleepPhase.deep), null);
  });
  test('conflicting phases are unknown regardless of input order', () {
    final a = night(phases),
        b = night([const SleepStage(3 * m, 6 * m, SleepPhase.rem)]);
    final s = SleepNightSummary([a, b]);
    expect(s.totals[SleepPhase.unknown], 3 * m);
    expect(s.totals, SleepNightSummary([b, a]).totals);
  });
  test('generic asleep data never claims REM or deep times', () {
    final s = SleepNightSummary([
      night([const SleepStage(0, 10 * m, SleepPhase.sleeping)]),
    ]);
    expect(s.asleepMs, 10 * m);
    expect(s.phaseDuration(SleepPhase.deep), null);
    expect(s.phaseDuration(SleepPhase.rem), null);
  });
  test('provider phases are clipped and gaps between separate sessions are excluded', () {
    final s = SleepNightSummary([
      night([const SleepStage(-m, 2 * m, SleepPhase.deep)], end: m),
      night(
        [const SleepStage(2 * m, 4 * m, SleepPhase.rem)],
        start: 2 * m,
        end: 3 * m,
      ),
    ]);
    expect(s.totalMs, 2 * m);
    expect(s.asleepMs, 2 * m);
    expect(s.awakenings, 0);
  });
  test('Health Connect codes remain compatible', () {
    expect(SleepPhase.fromHealthConnect(1), SleepPhase.awake);
    expect(SleepPhase.fromHealthConnect(3), SleepPhase.awake);
    expect(SleepPhase.fromHealthConnect(7), SleepPhase.awake);
    expect(SleepPhase.fromHealthConnect(2), SleepPhase.sleeping);
    expect(SleepPhase.fromHealthConnect(4), SleepPhase.light);
    expect(SleepPhase.fromHealthConnect(5), SleepPhase.deep);
    expect(SleepPhase.fromHealthConnect(6), SleepPhase.rem);
    expect(SleepPhase.fromHealthConnect(99), SleepPhase.unknown);
  });
}
