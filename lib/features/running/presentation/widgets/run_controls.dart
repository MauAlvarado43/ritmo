import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/features/running/application/run_tracker.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/live_timer.dart';
import 'package:fitness_local_first/ui/session_actions.dart';

class RunControls extends StatelessWidget {
  const RunControls({
    super.key,
    required this.state,
    required this.onPlayPause,
    required this.onFinish,
  });
  final RunTrackerState state;
  final VoidCallback onPlayPause, onFinish;

  @override
  Widget build(BuildContext context) {
    final run = state.run;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Text(
              'TIEMPO ACTIVO',
              style: TextStyle(color: muted, fontSize: 11, letterSpacing: 1.5),
            ),
            const SizedBox(height: 14),
            LiveTimer(
              elapsedMs: run?.elapsedMs ?? 0,
              startedAtMs: run?.timerStartedAtMs,
              large: true,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Text(
                      '${kmLabel(run?.distanceMm ?? 0)} km',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'DISTANCIA GPS',
                      style: TextStyle(color: muted, fontSize: 10),
                    ),
                  ],
                ),
                if (run != null)
                  Column(
                    children: [
                      Text(
                        paceLabel(
                          run.elapsedMs +
                              (run.timerStartedAtMs == null
                                  ? 0
                                  : (DateTime.now().millisecondsSinceEpoch -
                                            run.timerStartedAtMs!)
                                        .clamp(0, 31536000000)),
                          run.distanceMm,
                        ),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'RITMO PROMEDIO',
                        style: TextStyle(color: muted, fontSize: 10),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              state.message ?? 'Play inicia el cronómetro y la medición GPS. Lleva el teléfono contigo.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 20),
            if (run != null)
              SessionActions(
                running: run.status == 'running',
                pauseKey: const Key('run-play'),
                onPause: state.busy ? null : onPlayPause,
                onFinish: state.busy ? null : onFinish,
              )
            else
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('run-play'),
                  onPressed: state.busy ? null : onPlayPause,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(state.busy ? 'Iniciando…' : 'Iniciar carrera'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
