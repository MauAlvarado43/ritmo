import 'dart:async';

import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/ui/design.dart';

class LiveTimer extends StatefulWidget {
  const LiveTimer({
    super.key,
    required this.elapsedMs,
    required this.startedAtMs,
    this.large = false,
  });
  final int elapsedMs;
  final int? startedAtMs;
  final bool large;
  @override
  State<LiveTimer> createState() => _LiveTimerState();
}

class _LiveTimerState extends State<LiveTimer> {
  Timer? ticker;
  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (widget.startedAtMs != null && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed =
        widget.elapsedMs +
        (widget.startedAtMs == null
            ? 0
            : (DateTime.now().millisecondsSinceEpoch - widget.startedAtMs!)
                  .clamp(0, 31536000000));
    return Text(
      durationLabel(elapsed),
      style: TextStyle(
        fontSize: widget.large ? 48 : 29,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
        color: widget.large ? primary : Colors.white,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
