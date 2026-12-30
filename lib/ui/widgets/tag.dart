import 'package:flutter/material.dart';

import '../theme/skin.dart';

/// A short piece of data in a gray box: «90 × 10».
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: context.skin.surface, borderRadius: BorderRadius.circular(4)),
    child: Text(text, style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
  );
}
