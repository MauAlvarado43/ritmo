import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/domain/chart_value.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/hydration/application/providers.dart';
import 'package:fitness_local_first/features/hydration/presentation/water_card.dart';
import 'package:fitness_local_first/ui/chart.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/design.dart';

class WaterScreen extends ConsumerWidget {
  const WaterScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppFrame(
    index: 0,
    title: 'Agua',
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const DateSelector(),
        const WaterCard(),
        const SectionTitle('Historial por fecha'),
        ref
            .watch(waterEntriesProvider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('No se pudo leer el historial.'),
              data: (rows) {
                final totals = <String, int>{};
                for (final r in rows) {
                  totals.update(
                    r.performedOn,
                    (v) => v + r.amountMl,
                    ifAbsent: () => r.amountMl,
                  );
                }
                final days = totals.keys.toList()..sort();
                return Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: RecordChart(
                          values: [
                            for (final d in days)
                              ChartValue(d, totals[d]!.toDouble()),
                          ],
                          unit: 'ml',
                          color: secondary,
                        ),
                      ),
                    ),
                    for (final d in days.reversed)
                      Card(
                        child: ListTile(
                          title: Text('${dayLabel(d)} · ${parseDay(d).year}'),
                          trailing: Text('${totals[d]} ml'),
                        ),
                      ),
                  ],
                );
              },
            ),
      ],
    ),
  );
}
