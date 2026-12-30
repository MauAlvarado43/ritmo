import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/widgets/day_switcher.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import 'diet_editor.dart';
import 'diet_section.dart';
import 'eaten_summary.dart';
import 'food_day.dart';
import 'kcal_history.dart';
import 'meal_form.dart';
import 'meal_summary.dart';

class FoodTab extends StatefulWidget {
  const FoodTab({super.key});
  @override
  State<FoodTab> createState() => _FoodTabState();
}

class _FoodTabState extends State<FoodTab> with LiveState {
  /// Null for today, so that it goes on to the next day if the app stays open.
  DateTime? _chosen;
  DateTime get _day => _chosen ?? today;

  @override
  Widget build(BuildContext context) {
    final food = FoodDay(_day), extra = food.extra;
    void add() => push(context, MealForm(day: _day));
    return Screen(
      title: 'Comida',
      actions: [LinkButton('Agregar', Icons.add, add)],
      children: [
        DaySwitcher(
          _day,
          onChanged: (d) => setState(() => _chosen = iso(d) == iso(today) ? null : d),
        ),
        EatenSummary(food.eaten),
        if (food.planned.isNotEmpty) DietSection(food),
        if (food.diet == null)
          SectionTitle(
            'Comidas',
            aside: LinkButton(
              'Armar mi dieta',
              Icons.assignment_outlined,
              () => editMyDiet(context),
            ),
          )
        else if (extra.isNotEmpty || food.planned.isEmpty)
          SectionTitle(food.planned.isEmpty ? 'Comidas' : 'También comiste'),
        if (food.meals.isEmpty && food.planned.isEmpty)
          EmptyState(
            Icons.restaurant_outlined,
            'Nada anotado',
            action: LinkButton('Agregar comida', Icons.add, add),
          ),
        for (final meal in extra) MealRow(meal, day: _day),
        if (store.list('meals').length > 3) const KcalHistory(),
      ],
    );
  }
}
