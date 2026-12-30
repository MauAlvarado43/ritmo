import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/skin.dart';

class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) {
    final s = context.skin;
    return Container(
      decoration: BoxDecoration(color: s.surface, borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: [
          for (final (v, name) in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: v == value,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(v);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 40,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: v == value ? s.bg : null,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: v == value ? s.line : Colors.transparent),
                    ),
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: v == value ? FontWeight.w600 : FontWeight.w400,
                        color: v == value ? s.ink : s.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
