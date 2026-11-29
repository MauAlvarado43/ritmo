import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/record_origin.dart';
import 'package:fitness_local_first/features/sleep/application/providers.dart';
import 'package:fitness_local_first/features/sleep/application/sleep_sync.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/features/sleep/presentation/widgets/sleep_night_card.dart';
import 'package:fitness_local_first/features/sleep/presentation/widgets/sleep_dialog.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/ui/chart.dart';

class SleepScreen extends ConsumerWidget {
  const SleepScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = dateKey(ref.watch(selectedDayProvider)),
        status = ref.watch(sleepSyncProvider);
    return AppFrame(
      index: 0,
      title: 'Tu sueño',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const DateSelector(),
          Card(
            child: ListTile(
              leading: const Icon(Icons.sync, color: secondary),
              title: const Text('Importación automática'),
              subtitle: Text(
                status ?? 'Al abrir y volver a la app se revisan los datos autorizados de Health Connect.',
              ),
              onTap: () => context.push('/health/import?category=sleep'),
            ),
          ),
          const SizedBox(height: 16),
          ref
              .watch(sleepSessionsProvider)
              .when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('No se pudo leer el sueño.'),
                data: (all) {
                  final rows = all.where((s) => s.wakeDay == day).toList();
                  final night = SleepNightSummary(rows);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (night.totalMs == 0) ...[
                        const EmptyCard(
                          'Sin sueño en esta fecha.',
                          'Permite a Samsung Health compartir Sueño con Health Connect y autoriza su lectura en Ritmo.',
                          icon: Icons.bedtime_outlined,
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              context.push('/health/import?category=sleep'),
                          icon: const Icon(Icons.health_and_safety_outlined),
                          label: const Text('Configurar la importación'),
                        ),
                      ] else
                        SleepNightCard(
                          night: night,
                          offset: rows.first.endOffset,
                        ),
                      if (rows.isNotEmpty)
                        Text(
                          rows.map((s) => s.origin.label).toSet().join(' · '),
                          style: const TextStyle(color: muted, fontSize: 11),
                        ),
                      const SectionTitle('Últimas noches registradas'),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: RecordChart(
                            values: SleepSummary(all).chart,
                            unit: 'h',
                            color: secondary,
                            line: true,
                          ),
                        ),
                      ),
                      for (final s in rows.where(
                        (s) => s.origin == RecordOrigin.manual,
                      ))
                        ExpansionTile(
                          title: const Text('Registro local anterior'),
                          subtitle: Text(s.notes),
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => showDialog<bool>(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => SleepDialog(
                                      day: parseDay(s.wakeDay),
                                      editing: s,
                                      onSave: (a, b, q, n) => ref
                                          .read(sleepRepositoryProvider)
                                          .save(
                                            a,
                                            b,
                                            quality: q,
                                            notes: n,
                                            id: s.id,
                                          ),
                                    ),
                                  ),
                                  child: const Text('Corregir horario'),
                                ),
                                DeleteRecordButton(
                                  kind: 'sueño',
                                  name: dayLabel(s.wakeDay),
                                  onDelete: () => ref
                                      .read(sleepRepositoryProvider)
                                      .remove(s.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  );
                },
              ),
        ],
      ),
    );
  }
}
