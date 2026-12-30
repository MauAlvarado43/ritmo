import 'package:flutter/material.dart';

import '../theme/skin.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key, this.height = 6});
  final double value;
  final double height;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(1),
    child: TweenAnimationBuilder(
      tween: Tween(end: value.isFinite ? value.clamp(0.0, 1.0) : 0.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Stack(
        children: [
          Container(height: height, color: context.skin.line),
          FractionallySizedBox(
            widthFactor: v,
            child: Container(height: height, color: context.skin.ink),
          ),
        ],
      ),
    ),
  );
}
