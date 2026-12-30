import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/theme/skin.dart';

class DayMark extends StatelessWidget {
  const DayMark(this.day, this.trained, {super.key});
  final DateTime day;
  final bool trained;
  @override
  Widget build(BuildContext context) {
    final s = context.skin, now = iso(day) == iso(DateTime.now());
    return Semantics(
      label: '${dayNames[day.weekday - 1]} ${day.day}${trained ? ', entrenaste' : ''}',
      excludeSemantics: true,
      child: Column(
        children: [
          Text(
            dayLetters[day.weekday - 1],
            style: TextStyle(fontSize: 13, color: s.onBrand.withValues(alpha: .8)),
          ),
          const SizedBox(height: 4),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: trained ? s.onBrand : null,
              border: now && !trained ? Border.all(color: s.onBrand, width: 2) : null,
            ),
            child: trained
                ? Icon(Icons.check, size: 20, color: s.brand)
                : Text(
                    '${day.day}',
                    style: TextStyle(
                      fontWeight: now ? FontWeight.w600 : FontWeight.w400,
                      color: s.onBrand,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
