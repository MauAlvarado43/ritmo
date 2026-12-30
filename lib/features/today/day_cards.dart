import 'package:flutter/material.dart';

import '../../core/asked_tab.dart';
import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/sleep.dart';
import '../../ui/charts/night_chart.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/progress_bar.dart';
import '../../ui/widgets/stat_value.dart';
import '../../ui/widgets/surface_card.dart';
import '../food/food_day.dart';
import '../health/sleep_screen.dart';
import '../health/steps_screen.dart';
import '../water/add_water.dart';
import '../water/water_screen.dart';

/// How the rest of the day goes, apart from training.
class SleepCard extends StatelessWidget {
  const SleepCard(this.night, {super.key});
  final Doc night;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin, stages = night['stages'] as List? ?? const [];
    return SurfaceCard(
      onTap: () => push(context, const SleepScreen()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(
            Icons.bedtime_outlined,
            'Sueño',
            aside: '${clock(at(night['started_at']))} a ${clock(at(night['ended_at']))}',
          ),
          Text(duration(sleptIn(night) * 60), style: numStyle(28, color: skin.ink)),
          if (stages.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 10), child: NightChart(stages, height: 60)),
        ],
      ),
    );
  }
}

class FoodCard extends LiveWidget {
  const FoodCard({super.key});

  @override
  Widget build(BuildContext context) {
    final kcal = FoodDay(DateTime.now()).eaten.kcal, goal = store.goals['kcal'] as num;
    return _GoalCard(
      Icons.restaurant_outlined,
      'Comida',
      StatValue(number(kcal), 'de ${number(goal)} kcal'),
      kcal / goal,
      onTap: () => askedTab.value = MemberTab.food,
    );
  }
}

class StepsCard extends LiveWidget {
  const StepsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = store.stepsOn(DateTime.now()), goal = store.goals['steps'] as num;
    return _GoalCard(
      Icons.directions_walk,
      'Pasos',
      StatValue(
        steps == null ? 'Sin datos' : number(steps),
        'meta ${number(goal)}',
        size: steps == null ? 20 : 28,
      ),
      (steps ?? 0) / goal,
      onTap: () => push(context, const StepsScreen()),
    );
  }
}

class WaterCard extends LiveWidget {
  const WaterCard({super.key});

  @override
  Widget build(BuildContext context) {
    final water = store.waterOn(DateTime.now());
    return SurfaceCard(
      onTap: () => push(context, const WaterScreen()),
      child: Row(
        children: [
          Icon(Icons.water_drop_outlined, color: context.skin.link),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${trim(water / 1000)} L de agua',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                ),
                const SizedBox(height: 8),
                ProgressBar(water / (store.goals['water_ml'] as num)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          LinkButton('Tomé 250 ml', Icons.add, () => addWater(context, 250)),
        ],
      ),
    );
  }
}

/// A figure of the day and how much of its target it is.
class _GoalCard extends StatelessWidget {
  const _GoalCard(this.icon, this.title, this.value, this.progress, {required this.onTap});
  final IconData icon;
  final String title;
  final Widget value;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_CardTitle(icon, title), value, const SizedBox(height: 10), ProgressBar(progress)],
    ),
  );
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.icon, this.text, {this.aside});
  final IconData icon;
  final String text;
  final String? aside;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: context.skin.muted);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 19, color: context.skin.link),
          const SizedBox(width: 6),
          Text(text, style: style),
          if (aside != null) ...[const Spacer(), Text(aside!, style: style)],
        ],
      ),
    );
  }
}
