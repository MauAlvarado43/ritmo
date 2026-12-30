import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../domain/nutrition.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/hour.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/sheets.dart';
import '../../ui/widgets/surface_card.dart';
import 'food_picker.dart';
import 'portion_row.dart';

/// A meal of the diet in the editor: its name, its hour and its foods.
class DietMealCard extends StatelessWidget {
  const DietMealCard(this.meal, {super.key, required this.onChanged, required this.onRemove});
  final Doc meal;
  final VoidCallback onChanged, onRemove;

  List get _items => meal['items'] as List;

  Future<void> _addFood(BuildContext context) async {
    final food = await push<Doc>(context, const FoodPicker());
    if (food == null) return;
    _items.add(portionOf(food));
    onChanged();
  }

  Future<void> _rename(BuildContext context) async {
    await _editNameAndHour(context, meal);
    if (context.mounted) onChanged();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context),
          for (final (i, item) in _items.indexed)
            PortionRow(
              item,
              compact: true,
              onStep: (by) {
                changePortions(_items, i, by);
                onChanged();
              },
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: LinkButton('Agregar alimento', Icons.add, () => _addFood(context)),
          ),
        ],
      ),
    ),
  );

  Widget _head(BuildContext context) {
    final muted = context.skin.muted;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => _rename(context),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    '${meal['name']}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${meal['time']}', style: TextStyle(color: muted)),
                const SizedBox(width: 6),
                Icon(Icons.edit_outlined, size: 17, color: muted),
              ],
            ),
          ),
        ),
        Text(
          '${number(sumFoods(_items).kcal)} kcal',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        IconButton(
          tooltip: 'Quitar ${meal['name']}',
          icon: Icon(Icons.delete_outline, color: muted),
          onPressed: onRemove,
        ),
      ],
    );
  }
}

Future<void> _editNameAndHour(BuildContext context, Doc meal) async {
  final name = TextEditingController(text: meal['name']);
  await showSheet<void>(
    context,
    title: 'Comida',
    builder: (_) => StatefulBuilder(
      builder: (sheet, setState) => Column(
        children: [
          TextField(controller: name),
          const SizedBox(height: 12),
          DetailRow(
            'Hora',
            '${meal['time']}',
            onTap: () async {
              final hour = await showTimePicker(context: sheet, initialTime: hourOf(meal['time']));
              if (hour != null) setState(() => meal['time'] = hourText(hour));
            },
          ),
          const SizedBox(height: 14),
          AppButton('Listo', Icons.check, () => Navigator.pop(sheet)),
        ],
      ),
    ),
  );
  if (name.text.trim().isNotEmpty) meal['name'] = name.text.trim();
}
