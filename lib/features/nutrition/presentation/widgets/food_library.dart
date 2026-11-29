import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/features/nutrition/application/providers.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/food_form.dart';
import 'package:fitness_local_first/ui/delete_record_button.dart';
import 'package:fitness_local_first/ui/design.dart';

class FoodLibrary extends ConsumerWidget {
  const FoodLibrary({super.key, this.onSelect, this.selectionOnly = false});
  final ValueChanged<Food>? onSelect;
  final bool selectionOnly;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton.icon(
        key: const Key('create-food'),
        onPressed: () => showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const FoodForm(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Crear alimento'),
      ),
      const SizedBox(height: 16),
      ref
          .watch(foodsProvider)
          .when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => const Text('No se pudieron leer tus alimentos.'),
            data: (rows) => Column(
              children: [
                if (rows.isEmpty)
                  const EmptyCard(
                    'Tu banco de alimentos.',
                    'Guarda las kcal y macros de una porción para usarlos en tus comidas y menús.',
                    icon: Icons.kitchen_outlined,
                  ),
                for (final f in rows)
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(f.name),
                      subtitle: Text(
                        '${f.serving} · ${f.kcal} kcal${f.proteinMilliG == null ? '' : '\nProteína: ${macroLabel(f.proteinMilliG)} g'}',
                      ),
                      onTap: onSelect == null
                          ? () => showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => FoodForm(editing: f),
                            )
                          : () => onSelect!(f),
                      trailing: !selectionOnly
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Editar alimento',
                                  onPressed: () => showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => FoodForm(editing: f),
                                  ),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                DeleteRecordButton(
                                  kind: 'alimento',
                                  name: f.name,
                                  consequence: 'Se eliminará del banco de alimentos. Los menús y comidas ya registrados se conservarán.',
                                  onDelete: () => ref
                                      .read(foodRepositoryProvider)
                                      .remove(f.id),
                                ),
                              ],
                            )
                          : const Icon(Icons.add),
                    ),
                  ),
              ],
            ),
          ),
    ],
  );
}
