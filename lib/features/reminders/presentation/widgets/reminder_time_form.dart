import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fitness_local_first/ui/form_page.dart';

class ReminderTimeForm extends StatefulWidget {
  const ReminderTimeForm({super.key, required this.minuteOfDay});
  final int minuteOfDay;
  @override
  State<ReminderTimeForm> createState() => _ReminderTimeFormState();
}

class _ReminderTimeFormState extends State<ReminderTimeForm> {
  final form = GlobalKey<FormState>();
  late final hour = TextEditingController(
    text: '${widget.minuteOfDay ~/ 60}'.padLeft(2, '0'),
  );
  late final minute = TextEditingController(
    text: '${widget.minuteOfDay % 60}'.padLeft(2, '0'),
  );
  @override
  void dispose() {
    hour.dispose();
    minute.dispose();
    super.dispose();
  }

  Widget field(
    String label,
    String key,
    TextEditingController controller,
    int max,
  ) => TextFormField(
    key: Key(key),
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    maxLength: 2,
    decoration: InputDecoration(labelText: label),
    validator: (value) {
      final number = int.tryParse(value ?? '');
      return number == null || number < 0 || number > max
          ? 'Usa 0–$max.'
          : null;
    },
  );
  @override
  Widget build(BuildContext context) => FormPage(
    title: const Text('Hora del recordatorio'),
    content: SingleChildScrollView(
      padding: formScrollPadding,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Cada día a esta hora, en tu zona local. Usa el formato de 24 horas; por ejemplo, 18:30 para las 6:30 de la tarde.',
            ),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: field('Hora', 'reminder-hour', hour, 23)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  child: Text(':', style: TextStyle(fontSize: 24)),
                ),
                Expanded(child: field('Minuto', 'reminder-minute', minute, 59)),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        key: const Key('save-reminder-time'),
        onPressed: () {
          if (!form.currentState!.validate()) return;
          Navigator.pop(
            context,
            int.parse(hour.text) * 60 + int.parse(minute.text),
          );
        },
        child: const Text('Guardar hora'),
      ),
    ],
  );
}
