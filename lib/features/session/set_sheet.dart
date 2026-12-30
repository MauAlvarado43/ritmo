import 'package:flutter/material.dart';

import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/sheets.dart';
import 'session_exercise.dart';
import 'set_fields.dart';
import 'set_values.dart';

/// Changes the numbers of a set, or takes it away.
Future<void> showSetSheet(
  BuildContext context, {
  required String title,
  required SetValues values,
  required bool timed,
  required (String, IconData) save,
  required (String, IconData) remove,
  required Future<void> Function(SetValues) onSave,
  required Future<void> Function() onRemove,
}) {
  var now = values;
  return showSheet<void>(
    context,
    title: title,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setState) => Column(
        children: [
          SetFields(values: now, timed: timed, onChanged: (v) => setState(() => now = v)),
          const SizedBox(height: 18),
          AppButton(save.$1, save.$2, () async {
            await onSave(now);
            if (sheet.mounted) Navigator.pop(sheet);
          }),
          const SizedBox(height: 10),
          AppButton(remove.$1, remove.$2, () async {
            await onRemove();
            if (sheet.mounted) Navigator.pop(sheet);
          }, look: ButtonLook.danger),
        ],
      ),
    ),
  );
}
