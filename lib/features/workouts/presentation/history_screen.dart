import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/features/nutrition/application/providers.dart';
import 'package:fitness_local_first/features/running/application/providers.dart';
import 'package:fitness_local_first/features/running/application/run_tracker.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/workout_tile.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/destination_card.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});
  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  bool byDay = false;
  String kind = 'strength';
  @override
  Widget build(BuildContext context) {
    final day = dateKey(ref.watch(selectedDayProvider));
    return AppFrame(
      index: 2,
      title: 'Tu historia',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Cada registro cuenta.',
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const Text(
            'Consulta sesiones finalizadas y registros anteriores.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.push('/calendar'),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Calendario'),
              ),
              OutlinedButton.icon(
                key: const Key('history-progress'),
                onPressed: () => context.push('/stats'),
                icon: const Icon(Icons.insights_outlined),
                label: const Text('Progreso'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Todo')),
              ButtonSegment(value: true, label: Text('Por fecha')),
            ],
            selected: {byDay},
            onSelectionChanged: (s) => setState(() => byDay = s.single),
          ),
          if (byDay) const DateSelector(),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final item in {
                'strength': 'Fuerza',
                'running': 'Carreras',
                'food': 'Alimentación',
              }.entries)
                ChoiceChip(
                  label: Text(item.value),
                  selected: kind == item.key,
                  onSelected: (_) => setState(() => kind = item.key),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (kind == 'strength')
            ref
                .watch(historyProvider)
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => const Text('No se pudo leer el historial.'),
                  data: (all) {
                    final rows = all
                        .where((w) => !byDay || w.performedOn == day)
                        .toList();
                    return Column(
                      children: [
                        if (rows.isEmpty)
                          const EmptyCard(
                            'Sin sesiones finalizadas.',
                            'Los entrenamientos en curso se encuentran en Inicio y Entrenar.',
                          ),
                        for (final w in rows)
                          WorkoutTile(
                            w,
                            key: Key('history-${w.id}'),
                            onDelete: () => ref
                                .read(workoutRepositoryProvider)
                                .deleteWorkout(w.id),
                          ),
                      ],
                    );
                  },
                ),
          if (kind == 'running')
            ref
                .watch(runsProvider)
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) =>
                      const Text('No se pudieron leer las carreras.'),
                  data: (all) {
                    final rows = all
                        .where(
                          (r) =>
                              r.status == 'completed' &&
                              (!byDay || r.performedOn == day),
                        )
                        .toList();
                    return Column(
                      children: [
                        if (rows.isEmpty)
                          const EmptyCard(
                            'Sin carreras en este período.',
                            'Guarda un recorrido desde Entrenar → Carrera.',
                            icon: Icons.directions_run,
                          ),
                        for (final r in rows)
                          Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.directions_run,
                                color: secondary,
                              ),
                              title: Text(
                                '${kmLabel(r.distanceMm)} km · ${durationLabel(r.elapsedMs)}',
                              ),
                              subtitle: Text(
                                '${dayLabel(r.performedOn)} · ${r.source == 'gps' ? 'GPS' : 'Manual'}',
                              ),
                              trailing: DeleteRecordButton(
                                key: Key('delete-run-${r.id}'),
                                kind: 'carrera',
                                name:
                                    '${dayLabel(r.performedOn)} · ${kmLabel(r.distanceMm)} km · ${durationLabel(r.elapsedMs)}',
                                onDelete: () => ref
                                    .read(runTrackerProvider.notifier)
                                    .remove(r.id),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
          if (kind == 'food')
            ref
                .watch(mealsProvider)
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) =>
                      const Text('No se pudieron leer las comidas.'),
                  data: (all) {
                    final rows = all
                        .where((m) => !byDay || m.performedOn == day)
                        .toList();
                    return Column(
                      children: [
                        if (rows.isEmpty)
                          const EmptyCard(
                            'Sin comidas en este período.',
                            'Registra tus comidas desde Comidas.',
                            icon: Icons.restaurant_outlined,
                          ),
                        for (final m in rows)
                          Card(
                            child: ListTile(
                              title: Text(m.name),
                              subtitle: Text(
                                '${dayLabel(m.performedOn)} · ${m.kcal} kcal · ${m.status == 'eaten' ? 'Consumido' : 'Planeado'}',
                              ),
                              trailing: DeleteRecordButton(
                                key: Key('delete-meal-${m.id}'),
                                kind: 'comida',
                                name: '${m.name} · ${dayLabel(m.performedOn)}',
                                consequence: 'Se eliminará este registro. Tus menús y alimentos guardados se conservarán.',
                                onDelete: () => ref
                                    .read(nutritionRepositoryProvider)
                                    .removeMeal(m.id),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
          const SectionTitle('Más de tu histórico'),
          const DestinationCard(
            title: 'Sueño',
            subtitle: 'Ver tus noches por origen y período',
            icon: Icons.bedtime_outlined,
            route: '/sleep',
          ),
          const DestinationCard(
            title: 'Peso y medidas',
            subtitle: 'Consultar peso y cintura por fecha',
            icon: Icons.monitor_weight_outlined,
            route: '/body',
          ),
        ],
      ),
    );
  }
}
