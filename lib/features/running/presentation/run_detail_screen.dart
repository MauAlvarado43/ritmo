import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/features/running/application/run_tracker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/features/running/application/providers.dart';
import 'package:fitness_local_first/features/pulse/application/providers.dart';
import 'package:fitness_local_first/features/pulse/domain/pulse_analysis.dart';
import 'package:fitness_local_first/features/pulse/presentation/minute_pulse_chart.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/data_badge.dart';
import 'package:fitness_local_first/ui/secondary_scaffold.dart';

class RunDetailScreen extends ConsumerWidget {
  const RunDetailScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => SecondaryScaffold(
    title: 'Tu carrera',
    child: ref
        .watch(runsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('No se pudo leer la carrera.')),
          data: (rows) {
            final r = rows.where((r) => r.id == id).firstOrNull;
            if (r == null) {
              return const Center(
                child: Text('Esta carrera no existe o fue eliminada.'),
              );
            }
            final samples =
                (ref
                            .watch(
                              activityPulseSamplesProvider((
                                kind: 'run',
                                id: id,
                              )),
                            )
                            .value ??
                        [])
                    .where((p) => !p.simulated)
                    .toList();
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  dayLabel(r.performedOn),
                  style: const TextStyle(color: muted),
                ),
                const SizedBox(height: 10),
                const Text(
                  'A tu ritmo.',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    DataBadge(durationLabel(r.elapsedMs)),
                    DataBadge(
                      '${kmLabel(r.distanceMm)} km',
                      tone: BadgeTone.repetitions,
                    ),
                    DataBadge(
                      paceLabel(r.elapsedMs, r.distanceMm),
                      tone: BadgeTone.pounds,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  r.source == 'gps'
                      ? 'Distancia GPS aproximada'
                      : r.source == 'watch'
                      ? 'Registrada desde tu reloj'
                      : 'Registro manual',
                  style: const TextStyle(color: muted),
                ),
                const SectionTitle('Frecuencia por minuto'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (samples.isNotEmpty)
                          Text(
                            'Media: ${(samples.fold(0, (n, p) => n + p.bpmMilli) / samples.length / 1000).round()} · Máxima: ${samples.map((p) => p.bpmMilli).reduce((a, b) => a > b ? a : b) ~/ 1000} lpm',
                            style: const TextStyle(color: accent),
                          ),
                        const SizedBox(height: 14),
                        MinutePulseChart(
                          values: pulseByMinute(samples, r.createdAtMs),
                        ),
                      ],
                    ),
                  ),
                ),
                DeleteRecordButton(
                  key: Key('delete-run-$id'),
                  kind: 'carrera',
                  name: dayLabel(r.performedOn),
                  onDelete: () async {
                    await ref.read(runTrackerProvider.notifier).remove(id);
                    if (context.mounted) context.go('/');
                  },
                ),
                const Text(
                  'Solo lecturas reales asociadas a esta carrera. Los minutos sin muestras quedan vacíos.',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            );
          },
        ),
  );
}
