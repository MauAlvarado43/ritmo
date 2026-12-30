import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/skin.dart';
import 'rows.dart';

class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.on,
    required this.label,
    this.hint,
    required this.onChanged,
    this.trailing,
  });
  final bool on;
  final String label;
  final String? hint;
  final ValueChanged<bool>? onChanged;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Semantics(
    checked: on,
    child: ListRow(
      onTap: onChanged == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onChanged!(!on);
            },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckMark(on),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label),
                if (hint != null)
                  Text(hint!, style: TextStyle(fontSize: 14, color: context.skin.muted)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

class CheckMark extends StatelessWidget {
  const CheckMark(this.on, {super.key});
  final bool on;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 160),
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      color: on ? context.skin.ink : Colors.transparent,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: on ? context.skin.ink : context.skin.bar, width: 1.6),
    ),
    child: on ? Icon(Icons.check, size: 18, color: context.skin.bg) : null,
  );
}
