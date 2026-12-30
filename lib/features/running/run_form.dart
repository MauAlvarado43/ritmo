import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/when_rows.dart';

/// A run that was not measured with the app.
class RunForm extends StatefulWidget {
  const RunForm({super.key});
  @override
  State<RunForm> createState() => _RunFormState();
}

class _RunFormState extends State<RunForm> {
  DateTime when = DateTime.now().subtract(const Duration(hours: 1));
  final km = TextEditingController(), minutes = TextEditingController();
  String? error;
  Future<void> _save() async {
    final d = readNumber(km.text), m = readNumber(minutes.text);
    if (d == null || d <= 0 || d > 300 || m == null || m <= 0 || m > 2880) {
      return setState(() => error = 'Escribe la distancia y el tiempo.');
    }
    await store.put('runs', newId(), {
      'started_at': stamp(when),
      'seconds': (m * 60).round(),
      'meters': d * 1000,
      'source': 'manual',
      'route': [],
    });
    if (mounted) {
      toast(context, 'Carrera anotada');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: 'Anotar carrera',
    bottom: AppButton('Guardar carrera', Icons.save_outlined, _save),
    children: [
      WhenRows(when, (v) => setState(() => when = v)),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: LabeledField(
              'Kilómetros',
              child: TextField(
                key: const Key('run-km'),
                controller: km,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: LabeledField(
              'Minutos',
              child: TextField(
                key: const Key('run-min'),
                controller: minutes,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          ),
        ],
      ),
      if (error != null) Text(error!, style: TextStyle(color: context.skin.danger)),
    ],
  );
}
