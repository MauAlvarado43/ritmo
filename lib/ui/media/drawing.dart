import 'dart:async';

import 'package:flutter/material.dart';

class Drawing extends StatefulWidget {
  const Drawing(this.name, {super.key, this.moving = false});
  final String name;
  final bool moving;
  @override
  State<Drawing> createState() => _DrawingState();
}

class _DrawingState extends State<Drawing> {
  int frame = 1;
  Timer? timer;
  void _set() {
    timer?.cancel();
    timer = widget.moving && !MediaQuery.disableAnimationsOf(context)
        ? Timer.periodic(
            const Duration(milliseconds: 1200),
            (_) => setState(() => frame = 3 - frame),
          )
        : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _set();
  }

  @override
  void didUpdateWidget(Drawing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moving != widget.moving) _set();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(6),
    child: Image.asset(
      'assets/drawings/${widget.name}-$frame.webp',
      color: const Color(0xFF15171A),
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    ),
  );
}
