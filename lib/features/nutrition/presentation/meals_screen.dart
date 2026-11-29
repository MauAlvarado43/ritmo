import 'package:fitness_local_first/features/settings/application/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/application/selected_day_provider.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/nutrition.dart';
import 'package:fitness_local_first/features/nutrition/application/providers.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/meal_card.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/meal_dialog.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/meal_menu_card.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/date_selector.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/food_library.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/features/hydration/presentation/water_card.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/recorded_macros.dart';

class MealsScreen extends ConsumerStatefulWidget {
  const MealsScreen({super.key});
  @override
  ConsumerState<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends ConsumerState<MealsScreen> {
  int tab = 0;
  Future<void> form({
    MealMenu? menu,
    MealEntry? meal,
    bool template = false,
    bool planned = false,
    Food? food,
  }) async {
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MealDialog(
        day: ref.read(selectedDayProvider),
        menu: menu,
        meal: meal,
        template: template,
        planned: planned,
        initialFood: food,
        onSave:
            (
              day,
              name,
              desc,
              kcal,
              type,
              eaten,
              asMenu,
              minute,
              components,
            ) async {
              final repo = ref.read(nutritionRepositoryProvider);
              if (asMenu) {
                await repo.saveMenu(
                  name,
                  desc,
                  kcal,
                  type,
                  id: menu?.id,
                  components: components,
                );
              } else {
                await repo.saveMeal(
                  day,
                  name,
                  desc,
                  kcal,
                  type,
                  eaten: eaten,
                  menuId: menu?.id,
                  id: meal?.id,
                  minuteOfDay: minute,
                  components: components,
                );
              }
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = ref.watch(personalSettingsProvider).value?.dailyKcal;
    final day = dateKey(ref.watch(selectedDayProvider));
    final meals = ref.watch(mealsProvider),
        templates = ref.watch(menusProvider);
    return AppFrame(
      index: 0,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'ALIMENTA TU PROGRESO',
            style: TextStyle(
              color: accent,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Cada comida\ncuenta.',
            style: Theme.of(context).textTheme.displaySmall
                ?.copyWith(fontWeight: FontWeight.w800, height: 1.1),
          ),
          const DateSelector(),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Comidas')),
              ButtonSegment(value: 1, label: Text('Menús')),
              ButtonSegment(value: 3, label: Text('Agua')),
            ],
            selected: {tab == 2 ? 1 : tab},
            onSelectionChanged: (s) => setState(() => tab = s.single),
          ),
          const SizedBox(height: 20),
          if (tab == 3) const WaterCard(),
          if (tab == 0)
            meals.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('No se pudieron leer las comidas.'),
              data: (rows) {
                final items = rows.where((m) => m.performedOn == day).toList();
                final kcal = items
                    .where((m) => m.status == 'eaten')
                    .fold(0, (v, m) => v + m.kcal);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CONSUMIDO ESTE DÍA',
                              style: TextStyle(
                                color: muted,
                                fontSize: 10,
                                letterSpacing: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$kcal kcal',
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                            Text(
                              '${items.where((m) => m.status == 'eaten').length} comidas registradas · las planeadas se cuentan aparte',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                            RecordedMacros(
                              portions: [
                                for (final m in items.where(
                                  (m) => m.status == 'eaten',
                                ))
                                  ...FoodPortion.decode(m.componentsJson),
                              ],
                            ),
                            if (target != null) ...[
                              const SizedBox(height: 14),
                              Text(
                                'Tu meta: $target kcal',
                                style: const TextStyle(color: accent),
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: (kcal / target).clamp(0.0, 1.0),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      key: const Key('add-meal'),
                      onPressed: () => form(),
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar comida'),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => tab = 1),
                      icon: const Icon(Icons.menu_book_outlined),
                      label: const Text('Usar un menú guardado'),
                    ),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: EmptyCard(
                          '¿Qué comiste hoy?',
                          'Registra las kcal de cada comida o usa uno de tus menús.',
                          icon: Icons.restaurant_outlined,
                        ),
                      ),
                    for (final type in mealTypes)
                      if (items.any((m) => m.mealType == type)) ...[
                        SectionTitle(type),
                        for (final m in items.where((m) => m.mealType == type))
                          MealCard(
                            meal: m,
                            onMarkEaten: () => runUiAction(
                              context,
                              () => ref
                                  .read(nutritionRepositoryProvider)
                                  .markEaten(m.id),
                            ),
                            onEdit: () => form(meal: m),
                            onSaveMenu: () => runUiAction(
                              context,
                              () => ref
                                  .read(nutritionRepositoryProvider)
                                  .saveMenu(
                                    m.name,
                                    m.description,
                                    m.kcal,
                                    m.mealType,
                                    components: FoodPortion.decode(
                                      m.componentsJson,
                                    ),
                                  ),
                            ),
                            onRemove: () => ref
                                .read(nutritionRepositoryProvider)
                                .removeMeal(m.id),
                          ),
                      ],
                  ],
                );
              },
            ),
          if (tab == 1) ...[
            TextButton.icon(
              onPressed: () => setState(() => tab = 2),
              icon: const Icon(Icons.kitchen_outlined),
              label: const Text('Banco de alimentos'),
            ),
            const Text(
              'Plantillas para repetir tus comidas. Al usarlas se guarda una copia con sus kcal.',
              style: TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              key: const Key('add-menu'),
              onPressed: () => form(template: true),
              icon: const Icon(Icons.add),
              label: const Text('Crear menú'),
            ),
            const SizedBox(height: 16),
            templates.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('No se pudieron leer tus menús.'),
              data: (items) => Column(
                children: [
                  if (items.isEmpty)
                    const EmptyCard(
                      'Tus favoritos, a un toque.',
                      'Crea un menú con los alimentos y sus kcal para reutilizarlo.',
                      icon: Icons.menu_book_outlined,
                    ),
                  for (final m in items)
                    MealMenuCard(
                      menu: m,
                      onRecord: () => form(menu: m),
                      onPlan: () => form(menu: m, planned: true),
                      onEdit: () => form(menu: m, template: true),
                      onRemove: () => ref
                          .read(nutritionRepositoryProvider)
                          .removeMenu(m.id),
                    ),
                ],
              ),
            ),
          ],
          if (tab == 2) ...[
            TextButton.icon(
              onPressed: () => setState(() => tab = 1),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver a menús'),
            ),
            FoodLibrary(onSelect: (f) => form(food: f)),
          ],
        ],
      ),
    );
  }
}
