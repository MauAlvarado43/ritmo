import 'package:fitness_local_first/ui/form_page.dart';
import 'package:flutter/material.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/measurements.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/features/body/domain/body_sample.dart';
import 'package:fitness_local_first/ui/async_action.dart';

class MeasurementDialog extends StatefulWidget {
  const MeasurementDialog({
    super.key,
    required this.day,
    required this.onSave,
    this.editing,
  });
  final DateTime day;
  final BodySample? editing;
  final Future<void> Function(
    String day,
    int? weight,
    int? waist,
    String notes,
    int minute,
  )
  onSave;
  @override
  State<MeasurementDialog> createState() => _MeasurementDialogState();
}

class _MeasurementDialogState extends State<MeasurementDialog> {
  final weight = TextEditingController(),
      waist = TextEditingController(),
      notes = TextEditingController();
  late DateTime day;
  late TimeOfDay time;
  bool busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    day = widget.editing == null ? widget.day : parseDay(widget.editing!.day);
    final e = widget.editing;
    time = e?.minuteOfDay == null
        ? TimeOfDay.now()
        : TimeOfDay(hour: e!.minuteOfDay! ~/ 60, minute: e.minuteOfDay! % 60);
    weight.text = e?.weightGrams == null ? '' : formatKg(e!.weightGrams!);
    waist.text = e?.waistMm == null ? '' : cmLabel(e!.waistMm!);
    notes.text = e?.notes ?? '';
  }

  @override
  void dispose() {
    weight.dispose();
    waist.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (weight.text.trim().isEmpty || waist.text.trim().isEmpty) {
        throw const AppFailure('Registra peso y cintura juntos.');
      }
      await widget.onSave(
        dateKey(day),
        weight.text.trim().isEmpty ? null : parseWeightGrams(weight.text),
        waist.text.trim().isEmpty ? null : parseCmMm(waist.text),
        notes.text,
        time.hour * 60 + time.minute,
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
      title: Text(
        widget.editing == null ? 'Registrar medidas' : 'Editar medición',
      ),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              key: const Key('measurement-date'),
              onPressed: busy
                  ? null
                  : () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: day,
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && mounted) {
                        setState(() => day = picked);
                      }
                    },
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('${dayLabel(dateKey(day))} de ${day.year}'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const Key('measurement-time'),
              onPressed: busy
                  ? null
                  : () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: time,
                      );
                      if (picked != null && mounted) {
                        setState(() => time = picked);
                      }
                    },
              icon: const Icon(Icons.schedule),
              label: Text(time.format(context)),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('body-weight'),
              controller: weight,
              enabled: !busy,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Peso (kg)'),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('body-waist'),
              controller: waist,
              enabled: !busy,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Cintura (cm)'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: notes,
              enabled: !busy,
              maxLength: 1000,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
            ),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('save-measurement'),
          onPressed: busy ? null : save,
          child: Text(busy ? 'Guardando…' : 'Guardar medición'),
        ),
      ],
    ),
  );
}
