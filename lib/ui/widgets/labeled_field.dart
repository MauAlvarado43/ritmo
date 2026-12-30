import 'package:flutter/material.dart';

import '../theme/skin.dart';

class LabeledField extends StatelessWidget {
  const LabeledField(this.label, {super.key, required this.child, this.hint});
  final String label;
  final Widget child;
  final String? hint;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 5),
        child,
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(hint!, style: TextStyle(fontSize: 14, color: context.skin.muted)),
          ),
      ],
    ),
  );
}
