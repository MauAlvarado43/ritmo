import 'package:fitness_local_first/ui/form_page.dart';
import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/ui/async_action.dart';

class ManualRunDialog extends StatefulWidget {
  const ManualRunDialog({super.key, required this.day, required this.onSave});
  final DateTime day;
  final Future<void> Function(String day, int timeMs, int distanceMm) onSave;
  @override
  State<ManualRunDialog> createState() => _ManualRunDialogState();
}

class _ManualRunDialogState extends State<ManualRunDialog> {
  final minutes = TextEditingController(),
      seconds = TextEditingController(text: '0'),
      km = TextEditingController();
  final form = GlobalKey<FormState>();
  late DateTime day = widget.day;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    minutes.dispose();
    seconds.dispose();
    km.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.onSave(
        dateKey(day),
        (int.parse(minutes.text.trim()) * 60 + int.parse(seconds.text.trim())) *
            1000,
        parseDistanceMm(km.text),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = errorMessage(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: FormPage(
      title: const Text('Registrar carrera'),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                onPressed: busy
                    ? null
                    : () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: day,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (date != null && mounted) setState(() => day = date);
                      },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(dayLabel(dateKey(day))),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('run-minutes'),
                      controller: minutes,
                      enabled: !busy,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Minutos'),
                      validator: (v) =>
                          int.tryParse(v?.trim() ?? '') == null ||
                              int.parse(v!.trim()) < 0
                          ? 'Inválido'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      key: const Key('run-seconds'),
                      controller: seconds,
                      enabled: !busy,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Segundos'),
                      validator: (v) {
                        final n = int.tryParse(v?.trim() ?? '');
                        return n == null || n < 0 || n > 59 ? '0–59' : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('run-km'),
                controller: km,
                enabled: !busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Distancia (km)'),
                validator: (v) {
                  try {
                    parseDistanceMm(v ?? '');
                    return null;
                  } on AppFailure catch (e) {
                    return e.message;
                  }
                },
              ),
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: busy ? null : save,
          child: Text(busy ? 'Guardando…' : 'Guardar carrera'),
        ),
      ],
    ),
  );
}
