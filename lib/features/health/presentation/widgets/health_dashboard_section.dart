import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/health.dart';
import 'package:fitness_local_first/features/health/domain/dashboard.dart';
import 'package:fitness_local_first/ui/chart.dart';
import 'package:fitness_local_first/ui/design.dart';

class HealthDashboardSection extends StatelessWidget {
  const HealthDashboardSection({
    super.key,
    required this.dashboard,
    required this.metric,
    required this.onMetricChanged,
  });
  final HealthDashboard dashboard;
  final String metric;
  final ValueChanged<String> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    final d = dashboard;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d.recordCount == 0)
          const EmptyCard(
            'Sin datos importados en este período.',
            'Autoriza e importa los datos compartidos. Si faltan años anteriores, puedes descargar tus datos personales desde Samsung Health para preparar otra vía de importación.',
            icon: Icons.favorite_border,
          ),
        if (d.recordCount > 0) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in d.counts.entries)
                Chip(
                  label: Text(
                    '${healthKinds[entry.key]}: ${entry.value}${(entry.key == 'steps' || entry.key == 'distance')
                        ? ' días'
                        : entry.key == 'heart'
                        ? ' muestras'
                        : ' registros'}',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey('health-metric-$metric'),
                    initialValue: metric,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Métrica del histórico',
                    ),
                    items: [
                      for (final entry in healthKinds.entries.where(
                        (e) => e.key != 'exercise',
                      ))
                        DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                    ],
                    onChanged: (v) => onMetricChanged(v ?? 'steps'),
                  ),
                  const SizedBox(height: 18),
                  RecordChart(
                    values: d.charts[metric] ?? [],
                    unit: switch (metric) {
                      'steps' => 'pasos',
                      'weight' => 'kg',
                      'heart' => 'bpm',
                      'sleep' => 'h',
                      'nutrition' => 'kcal',
                      _ => 'km',
                    },
                    color: metric == 'heart' || metric == 'nutrition'
                        ? accent
                        : secondary,
                    line: metric == 'weight' || metric == 'heart',
                  ),
                  const SizedBox(height: 12),
                  Text(switch (metric) {
                    'steps' => 'Pasos por día calculados por Health Connect para Samsung Health, con su agregación de intervalos.',
                    'weight' => 'Última medición registrada de cada día. No se rellenan fechas sin mediciones.',
                    'heart' => 'Promedio de las muestras recibidas, agrupadas por su fecha de medición. No equivale a pulso continuo durante todo el día.',
                    'sleep' => 'Duración de los intervalos de sesión de sueño. Incluye posibles períodos despierto; no es una estimación de sueño efectivo.',
                    'nutrition' => 'Kcal que Samsung compartió; se omiten registros sin dato de energía. No se suman automáticamente a tus comidas manuales.',
                    _ => 'Distancia diaria calculada por Health Connect para Samsung Health. No se combina automáticamente con tus carreras manuales o GPS.',
                  }, style: const TextStyle(color: muted, fontSize: 12)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Origen: Samsung Health · Health Connect. Las sesiones importadas no añaden series ni cargas a tus entrenamientos de Ritmo.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
