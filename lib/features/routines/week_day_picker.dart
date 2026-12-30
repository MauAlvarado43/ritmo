import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/theme/skin.dart';

/// The days of the week, to turn on and off.
class WeekDayPicker extends StatelessWidget {
  const WeekDayPicker(this.days, {super.key, required this.onTap});

  /// Monday is 0.
  final List<int> days;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var d = 0; d < 7; d++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _Day(d, on: days.contains(d), onTap: () => onTap(d)),
          ),
        ),
    ],
  );
}

class _Day extends StatelessWidget {
  const _Day(this.day, {required this.on, required this.onTap});
  final int day;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Semantics(
      button: true,
      selected: on,
      label: dayNames[day],
      excludeSemantics: true,
      child: Material(
        color: on ? skin.brand : skin.surface,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                dayShort[day],
                style: TextStyle(fontWeight: FontWeight.w500, color: on ? skin.onBrand : skin.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
