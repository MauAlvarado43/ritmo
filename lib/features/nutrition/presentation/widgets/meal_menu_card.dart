import 'package:flutter/material.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/recorded_macros.dart';

class MealMenuCard extends StatelessWidget {
  const MealMenuCard({
    super.key,
    required this.menu,
    required this.onRecord,
    required this.onPlan,
    required this.onEdit,
    required this.onRemove,
  });
  final MealMenu menu;
  final VoidCallback onRecord, onPlan, onEdit;
  final Future<void> Function() onRemove;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  menu.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text('${menu.kcal} kcal', style: const TextStyle(color: accent)),
            ],
          ),
          const SizedBox(height: 6),
          Text(menu.description, style: const TextStyle(color: muted)),
          for (final p in FoodPortion.decode(menu.componentsJson))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${p.name} · ${p.quantityLabel} × ${p.serving}',
                style: const TextStyle(color: muted),
              ),
            ),
          RecordedMacros(portions: FoodPortion.decode(menu.componentsJson)),
          Wrap(
            spacing: 8,
            children: [
              TextButton(onPressed: onRecord, child: const Text('Registrar')),
              TextButton(onPressed: onPlan, child: const Text('Planear')),
              IconButton(
                tooltip: 'Editar menú',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
              ),
              DeleteRecordButton(
                kind: 'menú',
                name: menu.name,
                consequence: 'Se eliminará esta plantilla. Las comidas ya registradas se conservarán.',
                onDelete: onRemove,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
