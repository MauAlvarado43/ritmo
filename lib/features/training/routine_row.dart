import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../routines/routine_screen.dart';
import '../routines/routine_text.dart';
import '../session/session.dart';
import '../session/start_session.dart';

class RoutineRow extends LiveWidget {
  const RoutineRow(this.r, {super.key});
  final Doc r;
  @override
  Widget build(BuildContext context) {
    final items = (r['items'] as List).cast<Map>(),
        exercises = [for (final i in items) store.exercise('${i['exercise_id']}') ?? Doc.from(i)],
        k = context.skin,
        origin = originOf(r),
        last = store.workouts.where((w) => w['routine_id'] == r['id']).firstOrNull;
    return ListRow(
      onTap: () => push(context, RoutineScreen(r['id'])),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: items.isEmpty
                ? AspectRatio(
                    aspectRatio: 4 / 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: k.surface,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  )
                : ExerciseMedia(
                    exercises.firstWhere(ExerciseMedia.has, orElse: () => exercises.first),
                    radius: 5,
                    ratio: 4 / 3,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${r['name']}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                ),
                Text(
                  '${plural(items.length, 'ejercicio', 'ejercicios')} · ${daysText(r['days'])}',
                  style: TextStyle(color: k.muted),
                ),
                if (origin != null)
                  Text(
                    origin,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: k.link),
                  )
                else if (last != null)
                  Text(
                    'Última vez: ${ago(at(last['started_at'])).toLowerCase()}',
                    style: TextStyle(fontSize: 14, color: k.muted),
                  ),
              ],
            ),
          ),
          if (r['member_id'] == store.myId && items.isNotEmpty && Session.current == null)
            IconButton(
              tooltip: 'Empezar ${r['name']}',
              icon: Icon(Icons.play_circle_outline, size: 30, color: k.link),
              onPressed: () => startSession(context, r),
            )
          else
            Icon(Icons.chevron_right, color: k.muted),
        ],
      ),
    );
  }
}
