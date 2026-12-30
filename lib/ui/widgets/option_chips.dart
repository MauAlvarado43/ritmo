import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/skin.dart';

/// Options that scroll sideways.
class OptionChips<T> extends StatelessWidget {
  const OptionChips({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.padding = EdgeInsets.zero,
  });
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final s = context.skin;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final (v, name) in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Semantics(
                button: true,
                selected: v == value,
                child: Material(
                  color: v == value ? s.ink : s.surface,
                  borderRadius: BorderRadius.circular(6),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onChanged(v);
                    },
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        name,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: v == value ? s.bg : s.ink,
                        ),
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
