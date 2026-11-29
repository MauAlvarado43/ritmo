import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/domain/chart_value.dart';
import 'package:fitness_local_first/features/statistics/application/providers.dart';
import 'package:fitness_local_first/ui/chart.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/destination_card.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/features/sleep/presentation/widgets/sleep_night_card.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});
  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  String category = 'activity';
  String? exercise;
  Widget graph(
    String title,
    List<ChartValue> values,
    String unit, {
    Color color = primary,
    bool line = true,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 16),
          RecordChart(values: values, unit: unit, color: color, line: line),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final range = ref.watch(statsRangeProvider);
    return AppFrame(
      index: 2,
      title: 'Progreso',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Tu constancia, a la vista.',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          const Text(
            'Gráficas de tus registros. Los días sin datos quedan vacíos.',
            style: TextStyle(color: muted),
          ),
          const DestinationCard(
            key: Key('open-health'),
            title: 'Samsung Health',
            subtitle: 'Importar métricas compatibles con Health Connect',
            icon: Icons.favorite_outline,
            route: '/health/import',
          ),
          const SizedBox(height: 18),
          SegmentedButton<int>(
            segments: [
              for (final days in [7, 30, 90])
                ButtonSegment(value: days, label: Text('$days días')),
            ],
            selected: {range},
            onSelectionChanged: (v) =>
                ref.read(statsRangeProvider.notifier).set(v.single),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in {
                'activity': 'Ejercicio',
                'running': 'Carrera',
                'sleep': 'Sueño',
                'measures': 'Medidas',
                'food': 'Comida',
                'water': 'Agua',
                'pulse': 'Pulso',
              }.entries)
                ChoiceChip(
                  key: Key('stats-${entry.key}'),
                  label: Text(entry.value),
                  selected: category == entry.key,
                  onSelected: (_) => setState(() => category = entry.key),
                ),
            ],
          ),
          const SizedBox(height: 20),
          ref
              .watch(statsProvider)
              .when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => OutlinedButton(
                  onPressed: () => ref.invalidate(statsProvider),
                  child: const Text(
                    'No se pudieron leer las estadísticas. Reintentar',
                  ),
                ),
                data: (s) {
                  List<ChartValue> values(String key) => s.days[key] ?? [];
                  final selected =
                      exercise != null && s.progress.containsKey(exercise)
                      ? exercise!
                      : s.progress.keys.firstOrNull;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (category == 'activity') ...[
                        graph(
                          'Tiempo de actividad',
                          values('time'),
                          'min',
                          line: false,
                        ),
                        graph(
                          'Volumen de fuerza',
                          values('volume'),
                          'lb·repetición',
                        ),
                        graph(
                          'Series realizadas',
                          values('series'),
                          'series',
                          line: false,
                        ),
                        const SectionTitle('Progresión de cargas'),
                        if (selected != null) ...[
                          DropdownButtonFormField<String>(
                            initialValue: selected,
                            decoration: const InputDecoration(
                              labelText: 'Ejercicio',
                            ),
                            items: [
                              for (final key in s.progress.keys)
                                DropdownMenuItem(
                                  value: key,
                                  child: Text(
                                    key,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (v) => setState(() => exercise = v),
                          ),
                          const SizedBox(height: 12),
                          graph(
                            'Carga máxima registrada',
                            s.progress[selected]!,
                            'lb',
                          ),
                        ] else
                          const Text(
                            'Sin cargas registradas en este período.',
                            style: TextStyle(color: muted),
                          ),
                        const SectionTitle('Series por grupo muscular'),
                        for (final group in s.groups.entries)
                          ListTile(
                            title: Text(group.key),
                            trailing: Text(
                              '${group.value} series',
                              style: const TextStyle(color: primary),
                            ),
                          ),
                      ],
                      if (category == 'running') ...[
                        graph(
                          'Distancia por día',
                          values('km'),
                          'km',
                          color: secondary,
                          line: false,
                        ),
                        graph(
                          'Tiempo corriendo',
                          values('runTime'),
                          'min',
                          color: secondary,
                        ),
                      ],
                      if (category == 'sleep') ...[
                        graph(
                          'Tiempo de sueño registrado',
                          values('sleep'),
                          'h',
                          color: secondary,
                        ),
                        for (final phase in [
                          SleepPhase.awake,
                          SleepPhase.rem,
                          SleepPhase.light,
                          SleepPhase.deep,
                        ])
                          graph(
                            phase.label,
                            s.sleepPhases[phase.label] ?? [],
                            'min',
                            color: sleepColor(phase),
                          ),
                        const Text(
                          'El tiempo dormido excluye los tramos despiertos. Si el origen no entrega fases, la gráfica de duración conserva solo el horario registrado.',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                      if (category == 'measures') ...[
                        graph('Peso registrado', values('weight'), 'kg'),
                        graph(
                          'Cintura registrada',
                          values('waist'),
                          'cm',
                          color: secondary,
                        ),
                      ],
                      if (category == 'food') ...[
                        graph(
                          'Energía registrada',
                          values('kcal'),
                          'kcal',
                          color: accent,
                          line: false,
                        ),
                        for (final entry in {
                          'protein': 'Proteína',
                          'carbs': 'Carbohidratos',
                          'fat': 'Grasas',
                        }.entries)
                          graph(
                            entry.value,
                            values(entry.key),
                            'g',
                            color: accent,
                          ),
                        const Text(
                          'Macros calculados únicamente cuando están registrados en los alimentos. Una cantidad desconocida no se convierte en cero.',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                      if (category == 'water')
                        graph(
                          'Agua registrada',
                          values('water'),
                          'ml',
                          color: secondary,
                          line: false,
                        ),
                      if (category == 'pulse') ...[
                        graph(
                          'Pulso medio registrado',
                          s.heart,
                          'lpm',
                          color: accent,
                        ),
                        Text(
                          '${s.heartSampleCount} muestras reales. Las lecturas simuladas se excluyen.',
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ],
                  );
                },
              ),
          const SizedBox(height: 18),
          const DestinationCard(
            title: 'Calendario',
            subtitle: 'Explorar tus actividades y registros por fecha',
            icon: Icons.calendar_month_outlined,
            route: '/calendar',
          ),
          TextButton.icon(
            onPressed: () => context.push('/history'),
            icon: const Icon(Icons.history),
            label: const Text('Todas las actividades de fuerza'),
          ),
        ],
      ),
    );
  }
}
