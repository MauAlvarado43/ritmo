import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/ui/design.dart';

class RestCountdown extends StatefulWidget {
  const RestCountdown({
    super.key,
    required this.workout,
    required this.restElapsedMs,
  });
  final Workout workout;
  final int restElapsedMs;
  @override
  State<RestCountdown> createState() => _RestCountdownState();
}

class _RestCountdownState extends State<RestCountdown> {
  Timer? ticker;
  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining =
        (60 -
                (widget.workout.elapsedAt(
                          DateTime.now().millisecondsSinceEpoch,
                        ) -
                        widget.restElapsedMs) ~/
                    1000)
            .clamp(0, 60);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Text(
            'DESCANSO SUGERIDO',
            style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1),
          ),
          Text(
            '$remaining s',
            style: const TextStyle(
              fontSize: 48,
              color: primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'Puedes continuar cuando estés listo.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
