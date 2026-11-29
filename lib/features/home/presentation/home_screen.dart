import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/home/application/providers.dart';
import 'package:fitness_local_first/features/home/presentation/widgets/activity_summary_card.dart';
import 'package:fitness_local_first/features/hydration/application/providers.dart';
import 'package:fitness_local_first/features/nutrition/application/providers.dart';
import 'package:fitness_local_first/features/settings/application/providers.dart';
import 'package:fitness_local_first/features/sleep/application/providers.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/destination_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = dateKey(ref.watch(selectedDayProvider));
    final settings = ref.watch(personalSettingsProvider).value;
    final summary = ref.watch(dailySummaryProvider(day));
    final sleep = ref.watch(sleepSessionsProvider);
    final nights = sleep.value?.where((s) => s.wakeDay == day).toList() ?? [];
    final night = SleepNightSummary(nights);
    final meals = ref.watch(mealsProvider);
    final food =
        meals.value
            ?.where((m) => m.performedOn == day && m.status == 'eaten')
            .toList() ??
        [];
    final water = ref.watch(waterEntriesProvider);
    final ml =
        water.value
            ?.where((w) => w.performedOn == day)
            .fold(0, (n, w) => n + w.amountMl) ??
        0;
    final active = ref.watch(activeWorkoutProvider).value;
    return AppFrame(
      index: 0,
      title: 'Inicio',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            settings?.name.isNotEmpty == true
                ? 'Hola, ${settings!.name}.'
                : 'Tu día, a tu ritmo.',
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const DateSelector(),
          summary.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) =>
                const Text('No se pudo leer el resumen de actividad.'),
            data: (s) => ActivitySummaryCard(summary: s, day: day),
          ),
          const SizedBox(height: 16),
          if (active != null)
            DestinationCard(
              key: const Key('resume-workout'),
              title: 'Continuar entrenamiento',
              subtitle: 'Tu sesión sigue guardada',
              icon: Icons.play_arrow,
              route: '/workouts/$active',
            )
          else
            FilledButton.icon(
              key: const Key('start-workout'),
              onPressed: () => context.go('/training'),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Vamos a entrenar'),
            ),
          const SectionTitle('Tu resumen'),
          DestinationCard(
            title: 'Sueño',
            subtitle: night.totalMs == 0
                ? 'Sin registro en esta fecha'
                : '${night.hasStages && !night.complete ? '≥ ' : ''}${night.durationMs ~/ 3600000} h ${night.durationMs ~/ 60000 % 60} min${night.hasStages ? ' dormido' : ' de registro'}',
            icon: Icons.bedtime_outlined,
            route: '/sleep',
          ),
          DestinationCard(
            title: 'Comida',
            subtitle: meals.hasValue
                ? '${food.fold(0, (n, m) => n + m.kcal)} kcal · ${food.length} comidas registradas'
                : 'Cargando tus comidas…',
            icon: Icons.restaurant_outlined,
            route: '/meals',
          ),
          DestinationCard(
            title: 'Agua',
            subtitle: water.hasValue
                ? '$ml ml registrados'
                : 'Cargando tu agua…',
            icon: Icons.water_drop_outlined,
            route: '/water',
          ),
          const SectionTitle('Más de tu día'),
          const DestinationCard(
            title: 'Peso y cintura',
            subtitle: 'Ambas medidas, con su fecha y hora',
            icon: Icons.monitor_weight_outlined,
            route: '/body',
          ),
        ],
      ),
    );
  }
}
