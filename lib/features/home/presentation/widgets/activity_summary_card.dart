import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/home/domain/daily_summary.dart';
import 'package:fitness_local_first/ui/design.dart';

class ActivitySummaryCard extends StatefulWidget {
  const ActivitySummaryCard({
    super.key,
    required this.summary,
    required this.day,
  });
  final DailySummary summary;
  final String day;
  @override
  State<ActivitySummaryCard> createState() => _ActivitySummaryCardState();
}

class _ActivitySummaryCardState extends State<ActivitySummaryCard> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted &&
          (widget.summary.workouts.any((w) => w.timerStartedAtMs != null) ||
              widget.summary.runs.any((r) => r.timerStartedAtMs != null))) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                key: const Key('open-daily-activities'),
                onTap: () => context.push('/activities?day=${widget.day}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TIEMPO DE ACTIVIDAD',
                        style: TextStyle(
                          color: muted,
                          fontSize: 10,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        durationLabel(
                          s.elapsedAt(DateTime.now().millisecondsSinceEpoch),
                        ),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${s.activityCount} actividades · ver detalle ›',
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              key: const Key('performance-info'),
              borderRadius: BorderRadius.circular(50),
              onTap: () => showDialog<void>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Rendimiento de tus rutinas'),
                  content: const Text(
                    'Promedio del cumplimiento de las repeticiones previstas, limitado a las series planificadas. Una serie solo cuenta al guardarla. Las series extras no suben el score; las carreras aportan tiempo y distancia. Si no hay objetivos registrados, se muestra —.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Entendido'),
                    ),
                  ],
                ),
              ),
              child: SizedBox(
                width: 90,
                height: 90,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 90,
                      height: 90,
                      child: CircularProgressIndicator(
                        value: (s.score ?? 0) / 100,
                        strokeWidth: 6,
                        backgroundColor: primary.withValues(alpha: .12),
                      ),
                    ),
                    FittedBox(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${s.score ?? '—'}',
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Text(
                            'Rendimiento',
                            style: TextStyle(color: muted, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
