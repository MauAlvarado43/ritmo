import 'package:flutter/material.dart';

import '../../domain/strength.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/link_button.dart';
import '../session/set_sheet.dart';
import '../session/set_values.dart';
import 'workout_draft.dart';

/// An exercise of the session being written down: tap a set to change it.
class DraftExerciseRow extends StatelessWidget {
  const DraftExerciseRow(
    this.exercise, {
    super.key,
    required this.onChanged,
    required this.onRemove,
  });
  final DraftExercise exercise;
  final VoidCallback onChanged, onRemove;

  Future<void> _edit(BuildContext context, int i) => showSetSheet(
    context,
    title: '${exercise.name}, serie ${i + 1}',
    values: SetValues.of(exercise.sets[i]),
    timed: exercise.timed,
    save: ('Listo', Icons.check),
    remove: ('Quitar serie', Icons.remove_circle_outline),
    onSave: (v) async {
      exercise.sets[i].addAll(v.changes(timed: exercise.timed));
      onChanged();
    },
    onRemove: () async {
      exercise.sets.removeAt(i);
      exercise.sets.isEmpty ? onRemove() : onChanged();
    },
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(width: 60, child: ExerciseMedia(exercise.exercise, radius: 5, ratio: 4 / 3)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(exercise.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            IconButton(
              tooltip: 'Quitar ${exercise.name}',
              icon: Icon(Icons.close, color: context.skin.muted),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, set) in exercise.sets.indexed)
              _SetButton(setText(set), () => _edit(context, i)),
            LinkButton('Serie', Icons.add, () {
              exercise.addSet();
              onChanged();
            }),
          ],
        ),
      ],
    ),
  );
}

class _SetButton extends StatelessWidget {
  const _SetButton(this.text, this.onTap);
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.skin.surface,
    borderRadius: BorderRadius.circular(6),
    child: InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
      ),
    ),
  );
}
