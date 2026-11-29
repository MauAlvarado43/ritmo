import 'package:flutter/material.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/recorded_macros.dart';

class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.meal,
    required this.onMarkEaten,
    required this.onEdit,
    required this.onRemove,
    this.onSaveMenu,
  });
  final MealEntry meal;
  final VoidCallback onMarkEaten, onEdit;
  final Future<void> Function() onRemove;
  final VoidCallback? onSaveMenu;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${meal.kcal} kcal',
                style: const TextStyle(
                  color: accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (meal.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                meal.description,
                style: const TextStyle(color: muted),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              minuteLabel(meal.minuteOfDay),
              style: const TextStyle(color: muted),
            ),
          ),
          for (final p in FoodPortion.decode(meal.componentsJson))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${p.name} · ${p.quantityLabel} × ${p.serving}',
                style: const TextStyle(color: muted),
              ),
            ),
          RecordedMacros(portions: FoodPortion.decode(meal.componentsJson)),
          Row(
            children: [
              Expanded(
                child: meal.status == 'planned'
                    ? TextButton.icon(
                        onPressed: onMarkEaten,
                        icon: const Icon(Icons.check, size: 16),
                        label: const Text('Marcar comido'),
                      )
                    : const Text(
                        'Consumido',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
              ),
              IconButton(
                tooltip: 'Editar comida',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
              ),
              if (onSaveMenu != null)
                IconButton(
                  tooltip: 'Guardar comida como menú',
                  onPressed: onSaveMenu,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                ),
              DeleteRecordButton(
                key: Key('delete-meal-${meal.id}'),
                kind: 'comida',
                name: meal.name,
                consequence: 'Se eliminará este registro. Tus menús y alimentos guardados se conservarán.',
                onDelete: onRemove,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
