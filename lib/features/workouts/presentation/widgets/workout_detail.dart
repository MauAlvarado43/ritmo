import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/pulse/application/providers.dart';
import 'package:fitness_local_first/features/pulse/domain/pulse_analysis.dart';
import 'package:fitness_local_first/features/pulse/presentation/minute_pulse_chart.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/exercise_card.dart';
import 'package:fitness_local_first/ui/data_badge.dart';
import 'package:fitness_local_first/ui/design.dart';

final workoutWindowsProvider = StreamProvider.autoDispose
    .family<List<dynamic>, String>((ref, id) {
      final db = ref.watch(databaseProvider);
      return (db.select(db.localMetadata)
            ..where((m) => m.key.equals('exercise-windows:$id')))
          .watchSingleOrNull()
          .map(
            (r) =>
                r == null ? <dynamic>[] : jsonDecode(r.value) as List<dynamic>,
          );
    });

class WorkoutDetail extends ConsumerStatefulWidget {
  const WorkoutDetail({
    super.key,
    required this.workout,
    required this.onEdit,
    this.busy = false,
  });
  final Workout workout;
  final bool busy;
  final void Function(RecordedExercise e, RecordedSet s) onEdit;
  @override
  ConsumerState<WorkoutDetail> createState() => _WorkoutDetailState();
}

class _WorkoutDetailState extends ConsumerState<WorkoutDetail> {
  String exercise = '';
  @override
  Widget build(BuildContext context) {
    final w = widget.workout;
    final windowsState = ref.watch(workoutWindowsProvider(w.id));
    final windows = windowsState.value ?? [];
    final all =
        ref
            .watch(activityPulseSamplesProvider((kind: 'workout', id: w.id)))
            .value ??
        [];
    final real = all.where((s) => !s.simulated).toList();
    final samples = exercise.isEmpty
        ? real
        : pulseForExercise(real, windows, exercise);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(dayLabel(w.performedOn), style: const TextStyle(color: muted)),
        const SizedBox(height: 10),
        Text(
          w.title,
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            DataBadge(durationLabel(w.elapsedMs)),
            DataBadge('${w.setCount} series', tone: BadgeTone.repetitions),
            DataBadge(
              '${formatLb(w.volumeMilliLb)} lb·repetición',
              tone: BadgeTone.pounds,
            ),
          ],
        ),
        const SectionTitle('Frecuencia por minuto'),
        if (windows.isNotEmpty)
          DropdownButtonFormField<String>(
            initialValue: exercise,
            decoration: const InputDecoration(
              labelText: 'Datos de pulso incluidos',
            ),
            items: [
              const DropdownMenuItem(value: '', child: Text('Toda la sesión')),
              for (final e in w.exercises)
                DropdownMenuItem(
                  value: e.id,
                  child: Text(
                    e.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => exercise = v ?? ''),
          ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (samples.isNotEmpty)
                  Text(
                    'Media: ${(samples.fold(0, (n, s) => n + s.bpmMilli) / samples.length / 1000).round()} · Máxima: ${samples.map((s) => s.bpmMilli).reduce((a, b) => a > b ? a : b) ~/ 1000} lpm',
                    style: const TextStyle(color: accent),
                  ),
                const SizedBox(height: 14),
                MinutePulseChart(values: pulseByMinute(samples, w.startedAtMs)),
              ],
            ),
          ),
        ),
        Text(
          windows.isEmpty
              ? 'Esta sesión no tiene asociaciones de pulso por ejercicio. Se muestran las lecturas reales de toda la sesión.'
              : 'Medias de las muestras registradas por minuto desde el inicio. El ejercicio se asocia por el momento en que lo seleccionaste; las pausas sin lecturas quedan vacías.',
          style: const TextStyle(color: muted, fontSize: 12),
        ),
        const SectionTitle('Por ejercicio'),
        for (final e in w.exercises)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    e.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DataBadge('${e.sets.length} series'),
                      DataBadge(
                        '${e.sets.fold(0, (n, s) => n + s.repetitions)} repeticiones',
                        tone: BadgeTone.repetitions,
                      ),
                      DataBadge(
                        _pulseLabel(pulseForExercise(real, windows, e.id)),
                        tone: BadgeTone.pulse,
                      ),
                    ],
                  ),
                  ExpansionTile(
                    title: const Text('Ver y corregir series'),
                    children: [
                      ExerciseCard(
                        exercise: e,
                        completed: true,
                        busy: widget.busy,
                        onAddSet: () {},
                        onEditSet: (s) => widget.onEdit(e, s),
                        onRemoveSet: (_) {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _pulseLabel(List<dynamic> samples) => samples.isEmpty
      ? 'Sin pulso asociado'
      : '${(samples.fold<int>(0, (n, s) => n + (s.bpmMilli as int)) / samples.length / 1000).round()} lpm';
}
