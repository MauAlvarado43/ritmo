import 'package:flutter/material.dart';

import '../theme/skin.dart';

class EmptyState extends StatelessWidget {
  const EmptyState(this.icon, this.title, {super.key, this.text, this.action});
  final IconData icon;
  final String title;
  final String? text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
    child: Column(
      children: [
        Icon(icon, size: 40, color: context.skin.bar),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
        ),
        if (text != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              text!,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.skin.muted),
            ),
          ),
        if (action != null) Padding(padding: const EdgeInsets.only(top: 14), child: action),
      ],
    ),
  );
}
