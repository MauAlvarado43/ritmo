import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/hydration/application/providers.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/form_page.dart';

class WaterForm extends ConsumerStatefulWidget {
  const WaterForm({super.key, required this.day, this.editing});
  final DateTime day;
  final WaterEntry? editing;
  @override
  ConsumerState<WaterForm> createState() => _WaterFormState();
}

class _WaterFormState extends ConsumerState<WaterForm> {
  late DateTime day = widget.editing == null
      ? widget.day
      : parseDay(widget.editing!.performedOn);
  late TimeOfDay time = widget.editing == null
      ? TimeOfDay.now()
      : TimeOfDay(
          hour: widget.editing!.minuteOfDay ~/ 60,
          minute: widget.editing!.minuteOfDay % 60,
        );
  late final amount = TextEditingController(
    text: '${widget.editing?.amountMl ?? 250}',
  );
  bool busy = false;
  String? error;
  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref
          .read(waterRepositoryProvider)
          .save(
            dateKey(day),
            int.tryParse(amount.text) ?? 0,
            minute: time.hour * 60 + time.minute,
            id: widget.editing?.id,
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
      title: const Text('Registrar agua'),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('water-amount'),
              controller: amount,
              enabled: !busy,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Cantidad (ml)',
                helperText: 'El volumen que bebiste',
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () async {
                      final v = await showDatePicker(
                        context: context,
                        initialDate: day,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (v != null && mounted) setState(() => day = v);
                    },
              icon: const Icon(Icons.calendar_today),
              label: Text(dayLabel(dateKey(day))),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () async {
                      final v = await showTimePicker(
                        context: context,
                        initialTime: time,
                        initialEntryMode: TimePickerEntryMode.input,
                      );
                      if (v != null && mounted) setState(() => time = v);
                    },
              icon: const Icon(Icons.schedule),
              label: Text(minuteLabel(time.hour * 60 + time.minute)),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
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
          onPressed: busy ? null : save,
          child: Text(busy ? 'Guardando…' : 'Guardar agua'),
        ),
      ],
    ),
  );
}
