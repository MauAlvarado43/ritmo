import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../domain/muscles.dart';
import '../../domain/plates.dart';
import '../../domain/strength.dart';
import '../../ui/charts/barbell.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/navigation.dart';
import '../exercises/catalog_screen.dart';
import '../exercises/exercise_screen.dart';
import '../routines/routine_item.dart';
import 'finish_session.dart';
import 'session.dart';
import 'session_exercise.dart';
import 'sets_table.dart';

Future<void> addExerciseTo(BuildContext context) async {
  final exercise = await push<Doc>(context, const CatalogScreen(pick: true));
  if (exercise != null) await Session.current!.addExercise(itemFor(exercise));
}

/// The exercise of the moment: how it is done, what to load and its sets.
class CurrentExercise extends StatelessWidget {
  const CurrentExercise(this.session, this.exercise, this.values, {super.key});
  final Session session;
  final SessionExercise exercise;
  final SetValues values;

  Future<void> _swap(BuildContext context) async {
    final group = muscles[(exercise.item['muscles'] as List?)?.firstOrNull]?.$2;
    final other = await push<Doc>(context, CatalogScreen(pick: true, group: group));
    if (other != null) await Session.current!.replaceExercise(other);
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    children: [
      if (ExerciseMedia.has(exercise.exercise)) ...[
        ExerciseMedia(exercise.exercise, play: !session.paused),
        const SizedBox(height: 12),
      ],
      _title(context),
      if (exercise.note.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 6),
          child: Text(exercise.note, style: TextStyle(color: context.skin.muted)),
        ),
      if (exercise.usesBarbell && (values.lb ?? 0) >= 45) _LoadedBar(values),
      const SizedBox(height: 10),
      SetsTable(exercise, values),
      if (exercise.finished)
        Padding(padding: const EdgeInsets.only(top: 14), child: _whatFollows(context)),
    ],
  );

  Widget _title(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(exercise.name, style: numStyle(28, color: context.skin.ink)),
      ),
      IconButton(
        tooltip: 'Ver técnica',
        icon: const Icon(Icons.visibility_outlined),
        onPressed: () => push(context, ExerciseScreen(exercise.exercise)),
      ),
      IconButton(
        tooltip: 'Cambiar ejercicio',
        icon: const Icon(Icons.swap_horiz),
        onPressed: () => _swap(context),
      ),
      IconButton(
        tooltip: 'Agregar ejercicio',
        icon: const Icon(Icons.playlist_add),
        onPressed: () => addExerciseTo(context),
      ),
    ],
  );

  Widget _whatFollows(BuildContext context) => session.exercises.every((e) => e.finished)
      ? AppButton('Terminar entrenamiento', Icons.stop, () => finishSession(context, session))
      : AppButton('Siguiente ejercicio', Icons.arrow_forward, session.next, look: ButtonLook.plain);
}

/// The bar with its plates, and what the set says about one's strength.
class _LoadedBar extends StatelessWidget {
  const _LoadedBar(this.values);
  final SetValues values;

  @override
  Widget build(BuildContext context) {
    final lb = values.lb!, reps = values.reps, style = TextStyle(color: context.skin.muted);
    return Column(
      children: [
        Barbell(lb),
        Row(
          children: [
            Expanded(child: Text(platesText(lb), style: style)),
            if (reps != null) Text('1RM estimado ${number(oneRep(lb, reps))} lb', style: style),
          ],
        ),
      ],
    );
  }
}
