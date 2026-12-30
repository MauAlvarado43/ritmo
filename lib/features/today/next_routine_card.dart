import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/navigation.dart';
import '../routines/routine_screen.dart';
import '../session/start_session.dart';

class NextRoutineCard extends LiveWidget {
  const NextRoutineCard(this.r, this.now, {super.key});
  final Doc r;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final items = (r['items'] as List).cast<Map>(),
        shown = [for (final i in items) store.exercise('${i['exercise_id']}') ?? Doc.from(i)]
            .where(ExerciseMedia.has)
            .toList(),
        today = (r['days'] as List).contains(now.weekday - 1),
        next = (r['days'] as List).isEmpty
            ? null
            : [for (var i = 1; i < 8; i++) (now.weekday - 1 + i) % 7]
                  .firstWhere((d) => (r['days'] as List).contains(d), orElse: () => 0);
    return InkWell(
      onTap: () => push(context, RoutineScreen(r['id'])),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shown.isNotEmpty) ExerciseMedia(shown.first, play: true, radius: 0),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text('${r['name']}', style: numStyle(30, color: context.skin.ink)),
                    ),
                    Text(
                      today || next == null
                          ? plural(items.length, 'ejercicio', 'ejercicios')
                          : 'Te toca el ${dayNames[next].toLowerCase()}',
                      style: TextStyle(color: context.skin.muted),
                    ),
                  ],
                ),
                if (shown.isNotEmpty)
                  Container(
                    height: 40,
                    margin: const EdgeInsets.only(top: 12),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final e in shown)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ExerciseMedia(e, radius: 4, ratio: 4 / 3),
                          ),
                      ],
                    ),
                  ),
                if ('${r['notes'] ?? ''}'.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.only(left: 12),
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: context.skin.accent, width: 3)),
                      ),
                      child: Text('${r['notes']}', maxLines: 3, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                const SizedBox(height: 14),
                AppButton('Empezar', Icons.play_arrow, () => startSession(context, r)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
