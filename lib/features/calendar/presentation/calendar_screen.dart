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
import 'package:fitness_local_first/features/workouts/presentation/start_workout.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/workout_tile.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/features/body/application/providers.dart';
import 'package:fitness_local_first/features/sleep/application/providers.dart';
import 'package:fitness_local_first/domain/measurements.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/features/hydration/application/providers.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});
  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime? displayed;
  void changeMonth(DateTime month, int delta) {
    final next = DateTime(month.year, month.month + delta),
        selected = ref.read(selectedDayProvider);
    final count = DateTime(next.year, next.month + 1, 0).day;
    ref
        .read(selectedDayProvider.notifier)
        .select(DateTime(next.year, next.month, selected.day.clamp(1, count)));
    setState(() => displayed = next);
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(selectedDayProvider);
    final month = displayed ?? DateTime(selected.year, selected.month);
    final count = DateTime(month.year, month.month + 1, 0).day;
    final offset = month.weekday - 1;
    final workouts = ref.watch(historyProvider).value ?? [];
    final runs = ref.watch(runsProvider).value ?? [];
    final meals = ref.watch(mealsProvider).value ?? [];
    final body = ref.watch(bodyMeasurementsProvider).value ?? [];
    final sleep = ref.watch(sleepSessionsProvider).value ?? [];
    final water = ref.watch(waterEntriesProvider).value ?? [];
    final day = dateKey(selected);
    final dayWorkouts = workouts.where((w) => w.performedOn == day).toList();
    final dayRuns = runs
        .where((r) => r.performedOn == day && r.status == 'completed')
        .toList();
    final dayMeals = meals.where((m) => m.performedOn == day).toList();
    final dayBody = body.where((m) => m.day == day).toList();
    final daySleep = sleep.where((s) => s.wakeDay == day).toList();
    final dayWater = water.where((w) => w.performedOn == day).toList();
    return AppFrame(
      index: 2,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Tu constancia,\na la vista.',
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.w800, height: 1.1),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Mes anterior',
                        onPressed: () => changeMonth(month, -1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          '${monthNames[month.month - 1]} ${month.year}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Mes siguiente',
                        onPressed: () => changeMonth(month, 1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final label in ['L', 'M', 'M', 'J', 'V', 'S', 'D'])
                        Expanded(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: muted, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: ((offset + count + 6) ~/ 7) * 7,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          childAspectRatio: .8,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                    itemBuilder: (context, i) {
                      final number = i - offset + 1;
                      if (number < 1 || number > count) return const SizedBox();
                      final d = DateTime(month.year, month.month, number),
                          key = dateKey(d);
                      final marked = key == day;
                      return InkWell(
                        key: Key('day-$key'),
                        borderRadius: BorderRadius.circular(12),
                        onTap: () =>
                            ref.read(selectedDayProvider.notifier).select(d),
                        child: Container(
                          decoration: BoxDecoration(
                            color: marked ? primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$number',
                                style: TextStyle(
                                  color: marked ? background : Colors.white,
                                  fontWeight: marked
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  if (workouts.any((w) => w.performedOn == key))
                                    _dot(marked ? background : primary),
                                  if (runs.any(
                                    (r) =>
                                        r.performedOn == key &&
                                        r.status == 'completed',
                                  ))
                                    _dot(marked ? background : secondary),
                                  if (meals.any((m) => m.performedOn == key))
                                    _dot(marked ? background : accent),
                                  if (sleep.any((s) => s.wakeDay == key))
                                    _dot(marked ? background : secondary),
                                  if (body.any((m) => m.day == key))
                                    _dot(marked ? background : primary),
                                  if (water.any((w) => w.performedOn == key))
                                    _dot(marked ? background : secondary),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 12,
                    runSpacing: 5,
                    children: [
                      Text(
                        '● Fuerza',
                        style: TextStyle(color: primary, fontSize: 11),
                      ),
                      Text(
                        '● Carrera',
                        style: TextStyle(color: secondary, fontSize: 11),
                      ),
                      Text(
                        '● Comidas',
                        style: TextStyle(color: accent, fontSize: 11),
                      ),
                      Text(
                        '● Sueño / medidas / agua',
                        style: TextStyle(color: secondary, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(dayLabel(day)),
          if (dayWorkouts.isEmpty &&
              dayRuns.isEmpty &&
              dayMeals.isEmpty &&
              dayBody.isEmpty &&
              daySleep.isEmpty &&
              dayWater.isEmpty)
            const EmptyCard(
              'Sin registros en esta fecha.',
              'Elige otro día o registra lo que hiciste.',
            ),
          for (final w in dayWorkouts)
            WorkoutTile(
              w,
              onDelete: () =>
                  ref.read(workoutRepositoryProvider).deleteWorkout(w.id),
            ),
          for (final r in dayRuns)
            Card(
              child: ListTile(
                leading: const Icon(Icons.directions_run, color: secondary),
                title: Text(
                  '${kmLabel(r.distanceMm)} km · ${durationLabel(r.elapsedMs)}',
                ),
                subtitle: Text(r.source == 'gps' ? 'GPS' : 'Registro manual'),
                onTap: () => context.push('/runs/${r.id}'),
                trailing: DeleteRecordButton(
                  key: Key('delete-run-${r.id}'),
                  kind: 'carrera',
                  name:
                      '${dayLabel(r.performedOn)} · ${kmLabel(r.distanceMm)} km',
                  onDelete: () =>
                      ref.read(runTrackerProvider.notifier).remove(r.id),
                ),
              ),
            ),
          for (final m in dayMeals)
            Card(
              child: ListTile(
                leading: const Icon(Icons.restaurant_outlined, color: accent),
                title: Text(m.name),
                subtitle: Text(
                  '${m.mealType} · ${minuteLabel(m.minuteOfDay)} · ${m.kcal} kcal · ${m.status == 'eaten' ? 'Consumido' : 'Planeado'}',
                ),
                onTap: () => context.push('/meals'),
                trailing: DeleteRecordButton(
                  key: Key('delete-meal-${m.id}'),
                  kind: 'comida',
                  name: '${m.name} · ${dayLabel(m.performedOn)}',
                  consequence: 'Se eliminará este registro. Tus menús y alimentos guardados se conservarán.',
                  onDelete: () =>
                      ref.read(nutritionRepositoryProvider).removeMeal(m.id),
                ),
              ),
            ),
          const SizedBox(height: 18),
          if (dayWater.isNotEmpty)
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.water_drop_outlined,
                  color: secondary,
                ),
                title: Text(
                  'Agua · ${dayWater.fold(0, (n, w) => n + w.amountMl)} ml',
                ),
                subtitle: Text('${dayWater.length} registros'),
                onTap: () => context.push('/water'),
              ),
            ),
          for (final m in dayBody)
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.monitor_weight_outlined,
                  color: primary,
                ),
                title: Text(
                  [
                    if (m.weightGrams != null) '${formatKg(m.weightGrams!)} kg',
                    if (m.waistMm != null) 'Cintura ${cmLabel(m.waistMm!)} cm',
                  ].join(' · '),
                ),
                subtitle: Text(m.origin.label),
                onTap: () => context.push('/body'),
              ),
            ),
          for (final s in daySleep)
            Card(
              child: ListTile(
                leading: const Icon(Icons.bedtime_outlined, color: secondary),
                title: Text('Sueño · ${durationLabel(s.durationMs)}'),
                subtitle: Text(s.origin.label),
                onTap: () => context.push('/sleep'),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => context.push('/body'),
            icon: const Icon(Icons.monitor_weight_outlined),
            label: const Text('Registrar medidas en esta fecha'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => startWorkout(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Entrenamiento para este día'),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 1.2),
    child: Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}
