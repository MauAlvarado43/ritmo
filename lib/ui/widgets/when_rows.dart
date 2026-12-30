import 'package:flutter/material.dart';

import '../../core/format.dart';
import 'rows.dart';

/// The day and the hour of something that already happened.
class WhenRows extends StatelessWidget {
  const WhenRows(this.when, this.onChanged, {super.key});
  final DateTime when;
  final ValueChanged<DateTime> onChanged;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      DetailRow(
        'Día',
        iso(when) == iso(today) ? 'Hoy' : fullDate(when),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: when,
            firstDate: DateTime(2010),
            lastDate: today,
          );
          if (d != null) onChanged(DateTime(d.year, d.month, d.day, when.hour, when.minute));
        },
      ),
      DetailRow(
        'Hora',
        clock(when),
        onTap: () async {
          final t = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(when),
          );
          if (t != null) onChanged(DateTime(when.year, when.month, when.day, t.hour, t.minute));
        },
      ),
    ],
  );
}
