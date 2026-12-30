import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/sheets.dart';

/// Adds a food of one's own to the list.
Future<void> showNewFood(BuildContext context, String name) async {
  final c = {
    'name': TextEditingController(text: name),
    'portion': TextEditingController(text: '1 porción'),
    for (final x in ['kcal', 'protein', 'carbs', 'fat']) x: TextEditingController(),
  };
  String? error;
  await showSheet<void>(
    context,
    title: 'Nuevo alimento',
    builder: (x) => StatefulBuilder(
      builder: (x, up) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledField(
            'Nombre',
            child: TextField(
              controller: c['name'],
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          LabeledField('Porción', child: TextField(controller: c['portion'])),
          Row(
            children: [
              for (final (key, n) in const [
                ('kcal', 'kcal'),
                ('protein', 'Prot (g)'),
                ('carbs', 'Carb (g)'),
                ('fat', 'Grasa (g)'),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: LabeledField(
                      n,
                      child: TextField(
                        controller: c[key],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(error!, style: TextStyle(color: x.skin.danger)),
            ),
          AppButton('Guardar alimento', Icons.save_outlined, () async {
            final v = {
              for (final k in ['kcal', 'protein', 'carbs', 'fat'])
                k: c[k]!.text.trim().isEmpty ? 0 : readNumber(c[k]!.text),
            };
            if (c['name']!.text.trim().isEmpty || c['portion']!.text.trim().isEmpty) {
              return up(() => error = 'Escribe el nombre y la porción.');
            }
            if (v['kcal'] == 0 || v.values.any((n) => n == null || n < 0 || n > 9999)) {
              return up(() => error = 'Revisa los números. Las calorías son necesarias.');
            }
            await store.addFood({
              'name': c['name']!.text.trim(),
              'portion': c['portion']!.text.trim(),
              ...v,
            });
            if (x.mounted) Navigator.pop(x);
          }),
        ],
      ),
    ),
  );
}
