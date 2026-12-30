import 'package:flutter/material.dart';

import '../../domain/doc.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/number_stepper.dart';
import '../../ui/widgets/sheets.dart';

/// How an exercise of the routine is done: sets, repetitions, weight and rest.
/// Gives it back with its changes, or null if it was taken out.
Future<Doc?> editRoutineItem(BuildContext context, Doc of) async {
  final item = {...of}, timed = of['seconds'] != null;
  final note = TextEditingController(text: of['note']);
  var gone = false;
  await showSheet<void>(
    context,
    title: '${of['name']}',
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setState) {
        void change(String key, num? v) => setState(() => item[key] = v);
        final weight = NumberStepper(
          value: item['weight_lb'] ?? 0,
          step: 5,
          unit: 'lb',
          onChanged: (v) => change('weight_lb', v == 0 ? null : v),
        );
        final rest = NumberStepper(
          value: item['rest'] ?? 90,
          step: 15,
          unit: 's de descanso',
          max: 900,
          onChanged: (v) => change('rest', v.round()),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _pair(
              NumberStepper(
                value: item['sets'],
                step: 1,
                unit: 'series',
                min: 1,
                max: 20,
                onChanged: (v) => change('sets', v.round()),
              ),
              timed
                  ? NumberStepper(
                      value: item['seconds'],
                      step: 5,
                      unit: 'segundos',
                      min: 5,
                      max: 3600,
                      onChanged: (v) => change('seconds', v.round()),
                    )
                  : NumberStepper(
                      value: item['reps'] ?? 10,
                      step: 1,
                      unit: 'reps',
                      min: 1,
                      max: 200,
                      onChanged: (v) => change('reps', v.round()),
                    ),
            ),
            const SizedBox(height: 16),
            if (timed) rest else _pair(weight, rest),
            const SizedBox(height: 16),
            TextField(
              controller: note,
              maxLength: 300,
              decoration: const InputDecoration(hintText: 'Indicación (opcional)'),
            ),
            AppButton('Listo', Icons.check, () => Navigator.pop(sheet)),
            const SizedBox(height: 10),
            AppButton('Quitar de la rutina', Icons.remove_circle_outline, () {
              gone = true;
              Navigator.pop(sheet);
            }, look: ButtonLook.danger),
          ],
        );
      },
    ),
  );
  return gone ? null : {...item, 'note': note.text.trim()};
}

Widget _pair(Widget a, Widget b) => Row(
  children: [
    Expanded(child: a),
    const SizedBox(width: 18),
    Expanded(child: b),
  ],
);
