import 'package:flutter/material.dart';

import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/option_chips.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/sheets.dart';
import '../../ui/widgets/when_rows.dart';
import '../exercises/catalog_screen.dart';
import 'draft_exercise_row.dart';
import 'workout_draft.dart';

/// Writes down a session after the fact, or corrects one.
class LogWorkoutScreen extends StatefulWidget {
  const LogWorkoutScreen({super.key, this.of});
  final Doc? of;
  @override
  State<LogWorkoutScreen> createState() => _LogWorkoutScreenState();
}

class _LogWorkoutScreenState extends State<LogWorkoutScreen> {
  late final draft = WorkoutDraft(widget.of);
  bool get _isNew => widget.of == null;

  Future<void> _save() async {
    if (draft.problem case final problem?) return toast(context, problem, bad: true);
    await draft.save();
    if (!mounted) return;
    toast(context, _isNew ? 'Entrenamiento anotado' : 'Cambios guardados');
    Navigator.pop(context);
  }

  Future<void> _askMinutes() async {
    final v = await askNumber(context, 'duración', draft.minutes, unit: 'min');
    if (v != null && v >= 1 && v <= 600) setState(() => draft.minutes = v.round());
  }

  Future<void> _addExercise() async {
    final exercise = await push<Doc>(context, const CatalogScreen(pick: true));
    if (exercise != null) setState(() => draft.add(exercise));
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: _isNew ? 'Anotar entrenamiento' : 'Corregir',
    bottom: AppButton(
      _isNew ? 'Guardar entrenamiento' : 'Guardar cambios',
      Icons.save_outlined,
      _save,
    ),
    children: [
      WhenRows(draft.when, (v) => setState(() => draft.when = v)),
      DetailRow('Duración', '${draft.minutes} min', onTap: _askMinutes),
      if (_isNew && store.myRoutines.isNotEmpty) ...[
        const SectionTitle('Qué hiciste'),
        OptionChips<String?>(
          value: draft.routine,
          options: [for (final r in store.myRoutines) ('${r['id']}', '${r['name']}')],
          onChanged: (v) => setState(() => draft.useRoutine(store.get('routines', v)!)),
        ),
      ],
      const SizedBox(height: 10),
      for (final exercise in draft.exercises)
        DraftExerciseRow(
          exercise,
          onChanged: () => setState(() {}),
          onRemove: () => setState(() => draft.exercises.remove(exercise)),
        ),
      const SizedBox(height: 10),
      AppButton('Agregar ejercicio', Icons.add, _addExercise, look: ButtonLook.plain),
    ],
  );
}
