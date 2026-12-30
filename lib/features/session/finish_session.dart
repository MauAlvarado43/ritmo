import 'package:flutter/material.dart';

import '../../data/store/store.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/segmented_control.dart';
import '../../ui/widgets/sheets.dart';
import '../workouts/workout_screen.dart';
import 'session.dart';

/// Ends the session, asking how it went, and shows its summary. One without any set is thrown away.
Future<void> finishSession(BuildContext context, Session session) async {
  if (store.setsOf(session.id).isEmpty) return _discard(context, session);
  // Taken before: without a session its screen empties, and whoever asked is no longer there.
  final navigator = Navigator.of(context);
  final notes = TextEditingController();
  int? effort;
  final sure = await showSheet<bool>(
    context,
    title: 'Terminar ${session.name}',
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledField(
            '¿Qué tan pesado estuvo?',
            child: SegmentedControl<int?>(
              value: effort,
              options: const [(3, 'Ligero'), (6, 'Bien'), (8, 'Duro'), (10, 'Al límite')],
              onChanged: (v) => setState(() => effort = v),
            ),
          ),
          TextField(
            controller: notes,
            maxLines: 2,
            maxLength: 500,
            decoration: InputDecoration(
              hintText: store.coach == null
                  ? 'Nota para ti (opcional)'
                  : 'Nota para tu coach (opcional)',
            ),
          ),
          const SizedBox(height: 8),
          AppButton('Terminar', Icons.stop, () => Navigator.pop(sheet, true)),
        ],
      ),
    ),
  );
  if (sure != true) return;
  // It may have changed while the sheet was open: the rest that was running ends on its own.
  await Session.current!.finish(notes: notes.text.trim(), effort: effort);
  if (!navigator.mounted) return;
  await navigator.pushReplacement(
    MaterialPageRoute(builder: (_) => WorkoutScreen(session.id, fresh: true)),
  );
}

Future<void> _discard(BuildContext context, Session session) async {
  final navigator = Navigator.of(context);
  final sure = await confirm(
    context,
    title: '¿Salir sin entrenar?',
    text: 'No has guardado ninguna serie, así que esta sesión no se registra.',
    action: 'Descartar sesión',
  );
  if (!sure) return;
  await session.discard();
  if (navigator.mounted) navigator.pop();
}
