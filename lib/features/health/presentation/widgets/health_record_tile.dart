import 'package:flutter/material.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/health/presentation/health_record_display.dart';

class HealthRecordTile extends StatelessWidget {
  const HealthRecordTile(this.record, {super.key});
  final HealthRecord record;
  @override
  Widget build(BuildContext context) {
    final display = HealthRecordDisplay.fromRecord(record);
    return Card(
      child: ListTile(
        title: Text(display.title),
        subtitle: Text(
          '${dayLabel(display.day)} · ${display.detail}\nSamsung Health',
        ),
        isThreeLine: true,
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(display.title),
            content: SingleChildScrollView(
              child: SelectableText(display.details.join('\n\n')),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
