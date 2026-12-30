import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/more_menu.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';

class SleepForm extends StatefulWidget {
  const SleepForm({super.key, this.of});
  final Doc? of;
  @override
  State<SleepForm> createState() => _SleepFormState();
}

class _SleepFormState extends State<SleepForm> {
  late DateTime day = widget.of == null ? today : dayOf(at(widget.of!['ended_at']));
  late TimeOfDay bed = widget.of == null
          ? const TimeOfDay(hour: 23, minute: 0)
          : TimeOfDay.fromDateTime(at(widget.of!['started_at'])),
      up = widget.of == null
          ? const TimeOfDay(hour: 7, minute: 0)
          : TimeOfDay.fromDateTime(at(widget.of!['ended_at']));
  DateTime get end => DateTime(day.year, day.month, day.day, up.hour, up.minute);
  DateTime get start {
    final s = DateTime(day.year, day.month, day.day, bed.hour, bed.minute);
    return s.isBefore(end) ? s : s.subtract(const Duration(days: 1));
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: 'Anotar sueño',
    actions: [
      if (widget.of != null)
        MoreMenu([
          MenuAction(Icons.delete_outline, 'Eliminar noche', () async {
            Navigator.pop(context);
            await store.remove('sleep', widget.of!['id']);
          }, danger: true),
        ]),
    ],
    bottom: AppButton('Guardar', Icons.save_outlined, () async {
      await store.put('sleep', widget.of?['id'] ?? newId(), {
        'started_at': stamp(start),
        'ended_at': stamp(end),
        'stages': [],
        'source': 'manual',
      });
      if (context.mounted) Navigator.pop(context);
    }),
    children: [
      Text(duration(end.difference(start).inSeconds), style: numStyle(46, color: context.skin.ink)),
      const SizedBox(height: 10),
      DetailRow(
        'Desperté el',
        iso(day) == iso(today) ? 'Hoy' : longDate(day),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: day,
            firstDate: DateTime(2020),
            lastDate: today,
          );
          if (d != null) setState(() => day = d);
        },
      ),
      DetailRow(
        'Me dormí a las',
        bed.format(context),
        onTap: () async {
          final t = await showTimePicker(context: context, initialTime: bed);
          if (t != null) setState(() => bed = t);
        },
      ),
      DetailRow(
        'Me levanté a las',
        up.format(context),
        onTap: () async {
          final t = await showTimePicker(context: context, initialTime: up);
          if (t != null) setState(() => up = t);
        },
      ),
    ],
  );
}
