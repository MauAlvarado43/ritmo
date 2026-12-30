import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/sheets.dart';

/// Logs it at once and offers to take it back.
Future<void> addWater(BuildContext context, int ml, {DateTime? day}) async {
  final messenger = ScaffoldMessenger.of(context), undo = context.skin.bg, id = newId();
  await store.put('water', id, {'day': iso(day ?? today), 'ml': ml});
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // With an action it would stay until it is touched.
        persist: false,
        content: Text('$ml ml anotados'),
        action: SnackBarAction(
          label: 'Deshacer',
          textColor: undo,
          onPressed: () => store.remove('water', id),
        ),
      ),
    );
}

Future<void> askWater(BuildContext context, {required DateTime day}) async {
  final ml = await askNumber(context, 'cuánta agua', 300, unit: 'ml');
  if (ml == null || !context.mounted) return;
  if (ml < 1 || ml > 5000) {
    return toast(context, 'Escribe un número entre 1 y 5,000.', bad: true);
  }
  await addWater(context, ml.round(), day: day);
}
