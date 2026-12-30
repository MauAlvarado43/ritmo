import 'package:flutter/material.dart';

import '../../core/format.dart';

/// Goes from one day to another, up to today.
class DaySwitcher extends StatelessWidget {
  const DaySwitcher(this.day, {super.key, required this.onChanged});
  final DateTime day;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final isToday = iso(day) == iso(today);
    return Row(
      children: [
        IconButton(
          tooltip: 'Día anterior',
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onChanged(addDays(day, -1)),
        ),
        Expanded(
          child: InkWell(
            onTap: () => _pick(context),
            child: Text(
              isToday ? 'Hoy' : fullDate(day),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Día siguiente',
          icon: const Icon(Icons.chevron_right),
          onPressed: isToday ? null : () => onChanged(addDays(day, 1)),
        ),
      ],
    );
  }
}
