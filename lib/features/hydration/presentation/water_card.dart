import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/hydration/application/providers.dart';
import 'package:fitness_local_first/features/hydration/presentation/widgets/water_form.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';

class WaterCard extends ConsumerStatefulWidget {
  const WaterCard({super.key});
  @override
  ConsumerState<WaterCard> createState() => _WaterCardState();
}

class _WaterCardState extends ConsumerState<WaterCard> {
  bool busy = false;
  Future<void> quick(int ml) async {
    if (busy) return;
    setState(() => busy = true);
    await runUiAction(
      context,
      () => ref
          .read(waterRepositoryProvider)
          .save(dateKey(ref.read(selectedDayProvider)), ml),
    );
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final day = ref.watch(selectedDayProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ref
            .watch(waterEntriesProvider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('No se pudo leer el agua.'),
              data: (all) {
                final rows = all
                    .where((w) => w.performedOn == dateKey(day))
                    .toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.water_drop_outlined, color: secondary),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Agua del día',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        Text(
                          '${rows.fold(0, (n, w) => n + w.amountMl)} ml',
                          style: const TextStyle(
                            color: secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton.tonal(
                          key: const Key('water-250'),
                          onPressed: busy ? null : () => quick(250),
                          child: const Text('+ 250 ml'),
                        ),
                        FilledButton.tonal(
                          onPressed: busy ? null : () => quick(500),
                          child: const Text('+ 500 ml'),
                        ),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () => showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) => WaterForm(day: day),
                                ),
                          child: const Text('Otra cantidad'),
                        ),
                      ],
                    ),
                    if (rows.isNotEmpty)
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text('${rows.length} registros'),
                        children: [
                          for (final w in rows)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${w.amountMl} ml · ${minuteLabel(w.minuteOfDay)}',
                              ),
                              onTap: () => showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) => WaterForm(day: day, editing: w),
                              ),
                              trailing: DeleteRecordButton(
                                key: Key('delete-water-${w.id}'),
                                kind: 'agua',
                                name:
                                    '${w.amountMl} ml · ${dayLabel(w.performedOn)} · ${minuteLabel(w.minuteOfDay)}',
                                onDelete: () => ref
                                    .read(waterRepositoryProvider)
                                    .remove(w.id),
                              ),
                            ),
                        ],
                      ),
                    TextButton(
                      onPressed: () => context.push('/water'),
                      child: const Text('Ver historial de agua'),
                    ),
                  ],
                );
              },
            ),
      ),
    );
  }
}
