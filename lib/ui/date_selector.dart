import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/ui/design.dart';

class DateSelector extends ConsumerWidget {
  const DateSelector({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(selectedDayProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Día anterior',
            onPressed: () => ref
                .read(selectedDayProvider.notifier)
                .select(day.subtract(const Duration(days: 1))),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: TextButton.icon(
              key: const Key('select-day'),
              icon: const Icon(Icons.calendar_today_outlined, size: 17),
              label: Text(
                dayLabel(dateKey(day)),
                style: const TextStyle(color: Colors.white),
              ),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: day,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  ref.read(selectedDayProvider.notifier).select(picked);
                }
              },
            ),
          ),
          IconButton(
            tooltip: 'Día siguiente',
            onPressed: () => ref
                .read(selectedDayProvider.notifier)
                .select(day.add(const Duration(days: 1))),
            icon: const Icon(Icons.chevron_right),
          ),
          TextButton(
            onPressed: () =>
                ref.read(selectedDayProvider.notifier).select(DateTime.now()),
            child: const Text('Hoy', style: TextStyle(color: primary)),
          ),
        ],
      ),
    );
  }
}
