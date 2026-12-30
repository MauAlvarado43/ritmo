import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/body_metrics.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/sheets.dart';

class GoalsScreen extends LiveWidget {
  const GoalsScreen({super.key});
  static const all = [
    ('weekly_workouts', 'Entrenamientos por semana', '', 1, 14),
    ('kcal', 'Calorías al día', 'kcal', 800, 8000),
    ('protein', 'Proteína', 'g', 0, 600),
    ('carbs', 'Carbohidratos', 'g', 0, 1200),
    ('fat', 'Grasa', 'g', 0, 400),
    ('water_ml', 'Agua', 'ml', 250, 10000),
    ('sleep_min', 'Sueño', 'min', 180, 840),
    ('steps', 'Pasos', '', 500, 60000),
  ];
  @override
  Widget build(BuildContext context) {
    final g = store.goals,
        u = store.user,
        rest = restingKcal(
          u['sex'],
          store.latest('weight_kg'),
          u['height_cm'],
          u['birth_date'] == null ? null : age(parseDay(u['birth_date'])),
        );
    return Screen(
      title: 'Metas',
      children: [
        if (store.myDiet != null && store.myDiet!['scope'] != 'personal')
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Las de comida vienen de la dieta de tu coach.',
              style: TextStyle(color: context.skin.muted),
            ),
          ),
        for (final (key, name, unit, low, high) in all)
          DetailRow(
            name,
            key == 'sleep_min' ? duration((g[key] as num).toInt() * 60) : '${number(g[key])} $unit',
            onTap: () async {
              final v = await askNumber(context, name, g[key], unit: unit);
              if (v == null) return;
              if (v < low || v > high) {
                if (context.mounted) {
                  toast(
                    context,
                    'Escribe un número entre ${number(low)} y ${number(high)}.',
                    bad: true,
                  );
                }
                return;
              }
              await store.saveGoals({key: v.round()});
            },
          ),
        if (rest != null)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              'Tu cuerpo gasta unas ${number(rest.round())} kcal al día en reposo, sin contar lo que te mueves.',
              style: TextStyle(color: context.skin.muted),
            ),
          ),
      ],
    );
  }
}
