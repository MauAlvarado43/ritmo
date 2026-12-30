import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/nutrition.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/check_row.dart';
import '../../ui/widgets/more_menu.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/sheets.dart';
import 'diet_editor.dart';
import 'food_day.dart';
import 'meal_form.dart';
import 'meal_summary.dart';

/// The meals of the diet, to check off as they are eaten.
class DietSection extends StatelessWidget {
  const DietSection(this.food, {super.key});
  final FoodDay food;

  Doc get _diet => food.diet!;
  bool get _own => _diet['scope'] == 'personal';
  String get _title => _own
      ? '${_diet['name']}'
      : _diet['owner'] == null
      ? 'Tu dieta'
      : 'Dieta de ${'${_diet['owner']}'.split(' ').first}';

  Future<void> _delete(BuildContext context) async {
    final sure = await confirm(
      context,
      title: '¿Eliminar ${_diet['name']}?',
      text: 'Lo que ya comiste se queda anotado.',
      action: 'Eliminar dieta',
    );
    if (sure) await store.removeDiet(_diet['id']);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionTitle(
        _title,
        aside: !_own
            ? null
            : MoreMenu([
                MenuAction(Icons.edit_outlined, 'Editar dieta', () => editMyDiet(context, _diet)),
                MenuAction(
                  Icons.delete_outline,
                  'Eliminar dieta',
                  () => _delete(context),
                  danger: true,
                ),
              ]),
      ),
      if ('${_diet['notes'] ?? ''}'.isNotEmpty)
        Text('${_diet['notes']}', style: TextStyle(color: context.skin.muted)),
      for (final plan in food.planned) _PlannedMeal(food, plan),
    ],
  );
}

class _PlannedMeal extends StatelessWidget {
  const _PlannedMeal(this.food, this.plan);
  final FoodDay food;
  final Doc plan;

  @override
  Widget build(BuildContext context) {
    final done = food.logged(plan), items = (done ?? plan)['items'] as List;
    final macros = sumFoods(items);
    return ListRow(
      onTap: done == null ? null : () => push(context, MealForm(day: food.day, of: done)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            checked: done != null,
            label: 'Comí ${plan['name']}',
            child: InkWell(
              onTap: () => food.toggle(plan),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 2, 14, 12),
                child: CheckMark(done != null),
              ),
            ),
          ),
          Expanded(child: MealSummary('${plan['name']}', '${plan['time']}', items, macros)),
          Text(number(macros.kcal), style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
