import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/strength.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/stat_value.dart';
import '../session/start_session.dart';
import '../workouts/workout_screen.dart';

class DoneTodayCard extends LiveWidget {
  const DoneTodayCard(this.w, {super.key});
  final Doc w;
  @override
  Widget build(BuildContext context) {
    final sets = store.setsOf(w['id']);
    return InkWell(
      onTap: () => push(context, WorkoutScreen(w['id'])),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: context.skin.accent),
                const SizedBox(width: 8),
                Text('Ya entrenaste hoy', style: TextStyle(color: context.skin.muted)),
              ],
            ),
            const SizedBox(height: 6),
            Text('${w['name']}', style: numStyle(32, color: context.skin.ink)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: StatValue('${sets.length}', sets.length == 1 ? 'serie' : 'series')),
                Expanded(child: StatValue(number(volume(sets)), 'lb en total')),
                Expanded(child: StatValue(duration((w['seconds'] as num).toInt()), 'de tiempo')),
              ],
            ),
            const SizedBox(height: 16),
            AppButton(
              'Entrenar otra vez',
              Icons.replay,
              () => startSession(context, null),
              look: ButtonLook.plain,
              small: true,
            ),
          ],
        ),
      ),
    );
  }
}
