import 'package:flutter/material.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/ui/design.dart';

String sleepDuration(int ms) => '${ms ~/ 3600000} h ${(ms ~/ 60000) % 60} min';
String sleepTimeAt(int? ms, int offset) {
  if (ms == null) return '—';
  final d = DateTime.fromMillisecondsSinceEpoch(
    ms,
    isUtc: true,
  ).add(Duration(minutes: offset));
  return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

Color sleepColor(SleepPhase p) => switch (p) {
  SleepPhase.awake => const Color(0xFFEDB895),
  SleepPhase.rem => const Color(0xFFD2A7F7),
  SleepPhase.light => const Color(0xFF94B7EF),
  SleepPhase.deep => const Color(0xFF8671D6),
  SleepPhase.sleeping => const Color(0xFF9ECFC4),
  SleepPhase.unknown => muted,
};

class SleepNightCard extends StatelessWidget {
  const SleepNightCard({super.key, required this.night, required this.offset});
  final SleepNightSummary night;
  final int offset;
  @override
  Widget build(BuildContext context) {
    final phases = SleepPhase.values
        .where(
          (p) =>
              p != SleepPhase.unknown && p != SleepPhase.sleeping ||
              night.totals[p]! > 0,
        )
        .toList();
    Widget metric(String label, String value) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: muted)),
              const SizedBox(height: 7),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetricCard(
          label: night.hasStages
              ? 'Tiempo dormido'
              : 'Duración registrada · sin fases',
          value:
              '${night.hasStages && !night.complete ? '≥ ' : ''}${sleepDuration(night.durationMs)}',
          icon: Icons.bedtime_outlined,
          color: secondary,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            '${sleepTimeAt(night.segments.first.startMs, offset)} → ${sleepTimeAt(night.segments.last.endMs, offset)} · ${sleepDuration(night.totalMs)} de registro',
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ),
        if (night.hasStages) SleepTimeline(night: night, offset: offset),
        const SectionTitle('Tiempo por fase'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                for (final phase in phases)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: sleepColor(phase),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(phase.label)),
                            Text(
                              night.phaseDuration(phase) == null &&
                                      phase != SleepPhase.unknown
                                  ? 'No disponible'
                                  : sleepDuration(night.totals[phase]!),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        LinearProgressIndicator(
                          value: night.totals[phase]! / night.totalMs,
                          color: sleepColor(phase),
                          backgroundColor: muted.withValues(alpha: .1),
                          minHeight: 5,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          night.phaseDuration(phase) == null &&
                                  phase != SleepPhase.unknown
                              ? 'El origen no proporcionó esta fase'
                              : '${(night.totals[phase]! / night.totalMs * 100).toStringAsFixed(1)}% del registro',
                          style: const TextStyle(color: muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SectionTitle('Más de tu noche'),
        Row(
          children: [
            metric('Inicio del sueño', sleepTimeAt(night.sleepStart, offset)),
            metric('Último despertar', sleepTimeAt(night.sleepEnd, offset)),
          ],
        ),
        Row(
          children: [
            metric('Despertares intermedios', '${night.awakenings ?? '—'}'),
            metric(
              'Dormido / registro',
              night.asleepPercent == null ? '—' : '${night.asleepPercent}%',
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(
            !night.hasStages
                ? 'Solo se recibió el horario del registro. Las fases y el tiempo dormido no se pueden deducir de esa duración.'
                : !night.complete
                ? 'Hay tramos sin clasificar. Solo se suma el sueño confirmado; los despertares y el porcentaje no están disponibles.'
                : 'El tiempo dormido suma las fases registradas y excluye los tramos despierto. Los intervalos solapados se cuentan una sola vez.',
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class SleepTimeline extends StatefulWidget {
  const SleepTimeline({super.key, required this.night, required this.offset});
  final SleepNightSummary night;
  final int offset;
  @override
  State<SleepTimeline> createState() => _SleepTimelineState();
}

class _SleepTimelineState extends State<SleepTimeline> {
  SleepStage? selected;
  @override
  Widget build(BuildContext context) {
    final n = widget.night;
    final phases = SleepPhase.values
        .where(
          (p) =>
              p != SleepPhase.unknown && p != SleepPhase.sleeping ||
              n.totals[p]! > 0,
        )
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Así fue tu descanso',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, c) => GestureDetector(
                onTapDown: (tap) {
                  final start = n.segments.first.startMs,
                      span = n.segments.last.endMs - start;
                  final at =
                      start +
                      ((tap.localPosition.dx - 78) / (c.maxWidth - 78) * span)
                          .round();
                  final row = (tap.localPosition.dy / 28).floor();
                  if (row < 0 || row >= phases.length) return;
                  setState(
                    () => selected = n.segments
                        .where(
                          (s) =>
                              s.startMs <= at &&
                              s.endMs > at &&
                              s.phase == phases[row],
                        )
                        .firstOrNull,
                  );
                },
                child: SizedBox(
                  height: phases.length * 28 + 24,
                  child: CustomPaint(
                    painter: _SleepPainter(n, phases, widget.offset),
                  ),
                ),
              ),
            ),
            Text(
              selected == null
                  ? 'Toca un tramo para ver su horario y duración.'
                  : '${selected!.phase.label} · ${sleepTimeAt(selected!.startMs, widget.offset)}–${sleepTimeAt(selected!.endMs, widget.offset)} · ${sleepDuration(selected!.durationMs)}',
              style: const TextStyle(color: muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepPainter extends CustomPainter {
  _SleepPainter(this.night, this.phases, this.offset);
  final SleepNightSummary night;
  final List<SleepPhase> phases;
  final int offset;
  @override
  void paint(Canvas canvas, Size size) {
    final first = night.segments.first.startMs,
        last = night.segments.last.endMs;
    double x(int ms) => 78 + (ms - first) / (last - first) * (size.width - 78);
    void text(String t, Offset p) {
      final painter = TextPainter(
        text: TextSpan(
          text: t,
          style: const TextStyle(color: muted, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      painter.paint(canvas, p);
    }

    for (var i = 0; i < phases.length; i++) {
      final y = i * 28.0 + 12;
      text(phases[i].label, Offset(0, y - 6));
      canvas.drawLine(
        Offset(78, y),
        Offset(size.width, y),
        Paint()..color = muted.withValues(alpha: .12),
      );
    }
    for (final s in night.segments) {
      final y = phases.indexOf(s.phase) * 28.0 + 7;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x(s.startMs),
            y,
            (x(s.endMs) - x(s.startMs)).clamp(1, size.width),
            10,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = sleepColor(s.phase),
      );
    }
    text(sleepTimeAt(first, offset), Offset(78, phases.length * 28.0 + 4));
    text(
      sleepTimeAt(last, offset),
      Offset(size.width - 31, phases.length * 28.0 + 4),
    );
  }

  @override
  bool shouldRepaint(_SleepPainter old) =>
      old.night != night || old.offset != offset;
}
