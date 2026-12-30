import 'package:flutter/material.dart';

import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import 'rest_bar.dart';
import 'session.dart';
import 'session_exercise.dart';
import 'set_fields.dart';

/// The bottom of the session, within reach of the thumb: rest, the numbers and the button to save.
class SetRecorder extends StatelessWidget {
  const SetRecorder({
    super.key,
    required this.session,
    required this.exercise,
    required this.values,
    required this.onChanged,
    required this.onSave,
  });
  final Session session;
  final SessionExercise exercise;
  final SetValues values;
  final ValueChanged<SetValues> onChanged;
  final Future<void> Function() onSave;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.skin.bg,
      border: Border(top: BorderSide(color: context.skin.line)),
    ),
    padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.paddingOf(context).bottom),
    child: session.paused
        ? AppButton('Seguir entrenando', Icons.play_arrow, session.resume)
        : _numbers(),
  );

  Widget _numbers() {
    final rest = session.restUntil?.difference(DateTime.now()).inSeconds ?? 0;
    final extra = exercise.finished;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rest > 0)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: RestBar(session, rest)),
        SetFields(
          values: values,
          timed: exercise.timed,
          weightStep: exercise.usesBarbell ? 5 : 2.5,
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
        AppButton(
          extra ? 'Guardar serie extra' : 'Guardar serie',
          Icons.check,
          onSave,
          look: extra ? ButtonLook.plain : ButtonLook.main,
        ),
      ],
    );
  }
}
