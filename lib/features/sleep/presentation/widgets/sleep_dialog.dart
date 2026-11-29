import 'package:fitness_local_first/ui/form_page.dart';
import 'package:flutter/material.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/sleep/domain/sleep_session.dart';
import 'package:fitness_local_first/ui/async_action.dart';

class SleepDialog extends StatefulWidget {
  const SleepDialog({super.key, required this.onSave, this.editing, this.day});
  final DateTime? day;
  final SleepSession? editing;
  final Future<void> Function(
    DateTime start,
    DateTime end,
    int? quality,
    String notes,
  )
  onSave;
  @override
  State<SleepDialog> createState() => _SleepDialogState();
}

class _SleepDialogState extends State<SleepDialog> {
  late DateTime start, end;
  int? quality;
  final notes = TextEditingController();
  bool busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final now = DateTime.now(), editing = widget.editing;
    // Suggested form values only; nothing is saved until the user confirms.
    end = editing == null
        ? DateTime(
            (widget.day ?? now).year,
            (widget.day ?? now).month,
            (widget.day ?? now).day,
            7,
          )
        : DateTime.fromMillisecondsSinceEpoch(editing.endMs);
    if (end.isAfter(now)) end = DateTime(now.year, now.month, now.day - 1, 7);
    start = editing == null
        ? DateTime(end.year, end.month, end.day - 1, 23)
        : DateTime.fromMillisecondsSinceEpoch(editing.startMs);
    quality = editing?.quality;
    notes.text = editing?.notes ?? '';
  }

  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  Future<void> pick(bool waking) async {
    final value = waking ? end : start;
    final date = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (time == null || !mounted) return;
    final result = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (waking) {
        end = result;
      } else {
        start = result;
      }
    });
  }

  Future<void> save() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.onSave(start, end, quality, notes.text);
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
      title: Text(widget.editing == null ? 'Registrar sueño' : 'Editar sueño'),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Confirma las fechas y horas reales. La duración representa el intervalo en cama.',
            ),
            const SizedBox(height: 14),
            for (final waking in [false, true])
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: OutlinedButton(
                  key: Key(waking ? 'sleep-end' : 'sleep-start'),
                  onPressed: busy ? null : () => pick(waking),
                  child: Text(
                    '${waking ? 'Despertar' : 'Acostarme'}\n${formatLocalDate((waking ? end : start).millisecondsSinceEpoch)}',
                  ),
                ),
              ),
            DropdownButtonFormField<int>(
              initialValue: quality ?? 0,
              decoration: const InputDecoration(labelText: 'Cómo descansé'),
              items: [
                for (var i = 0; i < sleepQualities.length; i++)
                  DropdownMenuItem(value: i, child: Text(sleepQualities[i])),
              ],
              onChanged: busy
                  ? null
                  : (v) => setState(() => quality = v == 0 ? null : v),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('sleep-notes'),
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
          key: const Key('save-sleep'),
          onPressed: busy ? null : save,
          child: Text(busy ? 'Guardando…' : 'Guardar sueño'),
        ),
      ],
    ),
  );
}
