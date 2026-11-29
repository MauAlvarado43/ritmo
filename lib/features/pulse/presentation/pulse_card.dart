import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/features/pulse/application/providers.dart';
import 'package:fitness_local_first/features/pulse/application/activity_pulse.dart';
import 'package:fitness_local_first/ui/design.dart';

class PulseCard extends ConsumerStatefulWidget {
  const PulseCard({
    super.key,
    required this.activityId,
    required this.kind,
    this.active = false,
  });
  final String activityId, kind;
  final bool active;
  @override
  ConsumerState<PulseCard> createState() => _PulseCardState();
}

class _PulseCardState extends ConsumerState<PulseCard> {
  Timer? ticker;
  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: ref
          .watch(
            activityPulseSamplesProvider((
              kind: widget.kind,
              id: widget.activityId,
            )),
          )
          .when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) =>
                const Text('No se pudo leer el pulso de esta sesión.'),
            data: (all) {
              final real = all.where((p) => !p.simulated).toList(),
                  simulated = all.any((p) => p.simulated);
              final last = all.isEmpty ? null : all.last;
              final age = last == null
                  ? null
                  : max(
                          0,
                          DateTime.now().millisecondsSinceEpoch -
                              last.measuredAtMs,
                        ) ~/
                        1000;
              final live = widget.active && age != null && age <= 15;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.favorite_outline, color: accent),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Pulso de esta sesión',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        live ? '${(last!.bpmMilli / 1000).round()} bpm' : '—',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    live
                        ? '${last!.simulated ? 'SIMULADO · ' : ''}Lectura del reloj · hace $age s'
                        : last != null
                        ? 'Última lectura registrada: ${(last.bpmMilli / 1000).round()} bpm. ${widget.active ? 'Esperando una nueva lectura.' : 'Sesión en pausa o finalizada.'}'
                        : widget.active
                        ? 'Si registras aquí, usa Pulso para el teléfono en el Watch. Si entrenas solo con el reloj, inicia allí tu rutina o carrera.'
                        : 'Pulso disponible al iniciar el cronómetro y medir con Ritmo en el Watch.',
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                  if (real.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Media de lecturas: ${(real.fold(0, (n, s) => n + s.bpmMilli) / real.length / 1000).round()} · Máxima: ${(real.map((s) => s.bpmMilli).reduce(max) / 1000).round()} bpm',
                      style: const TextStyle(color: accent),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 110,
                      child: CustomPaint(painter: _PulsePlot(real)),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _time(real.first.measuredAtMs),
                          style: const TextStyle(color: muted, fontSize: 10),
                        ),
                        Text(
                          _time(real.last.measuredAtMs),
                          style: const TextStyle(color: muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                  if (simulated)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Hay lecturas simuladas; se excluyen de la gráfica y las estadísticas.',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                  if (ref.watch(activityPulseProvider) != null)
                    Text(
                      ref.watch(activityPulseProvider)!,
                      style: const TextStyle(color: muted),
                    ),
                  const Text(
                    'Se asocian por la hora de medición mientras el cronómetro está activo, incluso si llegan después de reconectar. La recepción es automática. Al terminar una sesión del reloj se detiene la medición.',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              );
            },
          ),
    ),
  );
}

String _time(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class _PulsePlot extends CustomPainter {
  _PulsePlot(this.samples);
  final List<HeartSample> samples;
  @override
  void paint(Canvas canvas, Size size) {
    final first = samples.first.measuredAtMs,
        span = max(1, samples.last.measuredAtMs - first);
    final lo = samples.map((s) => s.bpmMilli).reduce(min) / 1000 - 5,
        hi = samples.map((s) => s.bpmMilli).reduce(max) / 1000 + 5;
    final path = Path();
    for (var i = 0; i < samples.length; i++) {
      final s = samples[i],
          x = samples.length == 1
              ? size.width / 2
              : (samples[i].measuredAtMs - first) / span * size.width;
      final y = size.height * (1 - (s.bpmMilli / 1000 - lo) / (hi - lo));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      if (samples.length == 1) {
        canvas.drawCircle(Offset(x, y), 4, Paint()..color = accent);
      }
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
  bool shouldRepaint(_PulsePlot oldDelegate) => oldDelegate.samples != samples;
}
