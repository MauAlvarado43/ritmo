import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/features/home/application/providers.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/secondary_scaffold.dart';

class ActivityDayScreen extends ConsumerWidget {
  const ActivityDayScreen({super.key, required this.day});
  final String day;
  @override
  Widget build(BuildContext context, WidgetRef ref) => SecondaryScaffold(
    title: dayLabel(day),
    child: ref
        .watch(dailySummaryProvider(day))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('No se pudieron leer las actividades.')),
          data: (s) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SectionTitle('Tus actividades'),
              if (s.activityCount == 0)
                const EmptyCard(
                  'Sin actividades en esta fecha.',
                  'Tus sesiones aparecerán aquí al registrarlas.',
                ),
              for (final w in s.workouts)
                Card(
                  child: ListTile(
                    key: Key('activity-workout-${w.id}'),
                    leading: const Icon(Icons.fitness_center, color: primary),
                    title: Text(w.title),
                    subtitle: Text(
                      '${durationLabel(w.elapsedAt(DateTime.now().millisecondsSinceEpoch))} · ${w.setCount} series${w.isCompleted ? '' : ' · En curso'}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/workouts/${w.id}'),
                  ),
                ),
              for (final r in s.runs)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.directions_run, color: secondary),
                    title: Text(
                      r.status == 'completed' ? 'Carrera' : 'Carrera en curso',
                    ),
                    subtitle: Text(
                      '${durationLabel(r.elapsedMs)} · ${kmLabel(r.distanceMm)} km',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(
                      r.status == 'completed' ? '/runs/${r.id}' : '/running',
                    ),
                  ),
                ),
            ],
          ),
        ),
  );
}
