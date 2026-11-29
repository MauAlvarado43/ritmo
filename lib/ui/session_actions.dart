import 'package:flutter/material.dart';

import 'package:fitness_local_first/ui/palette.dart';

/// Session controls share meaning and spacing in strength training and running.
class SessionActions extends StatelessWidget {
  const SessionActions({
    super.key,
    required this.running,
    required this.onPause,
    required this.onFinish,
    this.pauseKey,
    this.finishKey,
  });
  final bool running;
  final VoidCallback? onPause, onFinish;
  final Key? pauseKey, finishKey;

  @override
  Widget build(BuildContext context) {
    final buttons = [
      FilledButton.icon(
        key: pauseKey,
        style: FilledButton.styleFrom(
          backgroundColor: pauseSurface,
          foregroundColor: pauseInk,
          minimumSize: const Size(0, 52),
        ),
        onPressed: onPause,
        icon: Icon(running ? Icons.pause_rounded : Icons.play_arrow_rounded),
        label: Text(running ? 'Pausar' : 'Reanudar'),
      ),
      FilledButton.icon(
        key: finishKey,
        style: FilledButton.styleFrom(
          backgroundColor: finishSurface,
          foregroundColor: finishInk,
          minimumSize: const Size(0, 52),
        ),
        onPressed: onFinish,
        icon: const Icon(Icons.stop_rounded),
        label: const Text('Finalizar'),
      ),
    ];
    return LayoutBuilder(
      builder: (context, limits) {
        final stacked =
            limits.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(15) > 23;
        return stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [buttons[0], const SizedBox(height: 12), buttons[1]],
              )
            : Row(
                children: [
                  Expanded(child: buttons[0]),
                  const SizedBox(width: 12),
                  Expanded(child: buttons[1]),
                ],
              );
      },
    );
  }
}
