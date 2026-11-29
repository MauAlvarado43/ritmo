import 'package:flutter/material.dart';
import 'package:fitness_local_first/features/body/presentation/widgets/bmi_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/chart_value.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/measurements.dart';
import 'package:fitness_local_first/domain/record_origin.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/body/application/providers.dart';
import 'package:fitness_local_first/features/body/domain/body_sample.dart';
import 'package:fitness_local_first/features/body/presentation/widgets/measurement_dialog.dart';
import 'package:fitness_local_first/ui/chart.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/ui/period_chips.dart';

class BodyScreen extends ConsumerStatefulWidget {
  const BodyScreen({super.key});
  @override
  ConsumerState<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends ConsumerState<BodyScreen> {
  RecordOrigin origin = RecordOrigin.manual;
  int days = 30;
  String metric = 'weight';
  Future<void> form({BodySample? editing}) async {
    final today = DateTime.now(), selected = ref.read(selectedDayProvider);
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MeasurementDialog(
        day: selected.isAfter(today) ? today : selected,
        editing: editing,
        onSave: (day, weight, waist, notes, minute) async {
          await ref
              .read(bodyRepositoryProvider)
              .save(
                day,
                weightGrams: weight,
                waistMm: waist,
                notes: notes,
                minuteOfDay: minute,
                id: editing?.id,
              );
        },
      ),
    );
    if (saved == true && mounted) {
      setState(() {
        origin = RecordOrigin.manual;
        days = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AppFrame(
    index: 0,
    title: 'Peso y medidas',
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Tu evolución, a tu manera.',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        const Text(
          'Registra peso y cintura en la fecha en que los mediste. Puedes completar solo uno.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 18),
        const BmiCard(),
        FilledButton.icon(
          key: const Key('add-measurement'),
          onPressed: form,
          icon: const Icon(Icons.add),
          label: const Text('Registrar medidas'),
        ),
        const SizedBox(height: 18),
        SegmentedButton<RecordOrigin>(
          segments: [
            for (final o in RecordOrigin.values)
              ButtonSegment(value: o, label: Text(o.label)),
          ],
          selected: {origin},
          onSelectionChanged: (v) => setState(() => origin = v.single),
        ),
        const SizedBox(height: 12),
        PeriodChips(days: days, onChanged: (v) => setState(() => days = v)),
        const SizedBox(height: 14),
        ref
            .watch(bodyMeasurementsProvider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('No se pudieron leer tus medidas.'),
              data: (all) {
                final now = DateTime.now(), end = dateKey(DateTime.now());
                final first = dateKey(
                  DateTime(now.year, now.month, now.day - days + 1),
                );
                final rows = all
                    .where(
                      (r) =>
                          r.origin == origin &&
                          (days == 0 ||
                              (r.day.compareTo(first) >= 0 &&
                                  r.day.compareTo(end) <= 0)),
                    )
                    .toList();
                final values = <String, int>{};
                for (final row in rows) {
                  final v = metric == 'weight' ? row.weightGrams : row.waistMm;
                  if (v != null) values.putIfAbsent(row.day, () => v);
                }
                final dates = values.keys.toList()..sort();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: metric,
                              decoration: const InputDecoration(
                                labelText: 'Ver evolución de',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'weight',
                                  child: Text('Peso (kg)'),
                                ),
                                DropdownMenuItem(
                                  value: 'waist',
                                  child: Text('Cintura (cm)'),
                                ),
                              ],
                              onChanged: (v) => setState(() => metric = v!),
                            ),
                            const SizedBox(height: 16),
                            RecordChart(
                              values: [
                                for (final day in dates)
                                  ChartValue(
                                    day,
                                    values[day]! /
                                        (metric == 'weight' ? 1000 : 10),
                                  ),
                              ],
                              unit: metric == 'weight' ? 'kg' : 'cm',
                              line: true,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Última medición registrada de cada fecha. Los días sin mediciones quedan vacíos.',
                              style: TextStyle(color: muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (origin == RecordOrigin.samsung)
                      TextButton.icon(
                        onPressed: () => context.push('/health/import'),
                        icon: const Icon(Icons.download),
                        label: const Text('Importar peso de Samsung Health'),
                      ),
                    const SectionTitle('Historial de medidas'),
                    if (rows.isEmpty)
                      const EmptyCard(
                        'Aún no hay mediciones en este período.',
                        'Registra tus medidas o consulta otro origen y período.',
                        icon: Icons.monitor_weight_outlined,
                      ),
                    for (final row in rows)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${dayLabel(row.day)} de ${parseDay(row.day).year}${row.minuteOfDay == null ? '' : ' · ${(row.minuteOfDay! ~/ 60).toString().padLeft(2, '0')}:${(row.minuteOfDay! % 60).toString().padLeft(2, '0')}'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 12,
                                children: [
                                  if (row.weightGrams != null)
                                    Text(
                                      '${formatKg(row.weightGrams!)} kg',
                                      style: const TextStyle(
                                        color: primary,
                                        fontSize: 20,
                                      ),
                                    ),
                                  if (row.waistMm != null)
                                    Text(
                                      'Cintura ${cmLabel(row.waistMm!)} cm',
                                      style: const TextStyle(
                                        color: secondary,
                                        fontSize: 18,
                                      ),
                                    ),
                                ],
                              ),
                              Text(
                                row.origin.label,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                              if (row.notes.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(row.notes),
                                ),
                              if (row.origin == RecordOrigin.manual)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      tooltip: 'Editar medición',
                                      onPressed: () => form(editing: row),
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                    DeleteRecordButton(
                                      key: Key('delete-measurement-${row.id}'),
                                      kind: 'medición',
                                      name: dayLabel(row.day),
                                      onDelete: () => ref
                                          .read(bodyRepositoryProvider)
                                          .remove(row.id),
                                    ),
                                  ],
                                ),
                            ],
                          ),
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
