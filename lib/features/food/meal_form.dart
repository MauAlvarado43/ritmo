import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/nutrition.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/hour.dart';
import '../../ui/widgets/more_menu.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/option_chips.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import 'food_picker.dart';
import 'macro_line.dart';
import 'portion_row.dart';

/// Writes down a meal with its foods, or corrects it.
class MealForm extends StatefulWidget {
  const MealForm({super.key, required this.day, this.of});
  final DateTime day;
  final Doc? of;
  @override
  State<MealForm> createState() => _MealFormState();
}

class _MealFormState extends State<MealForm> {
  late String name =
      widget.of?['name'] ??
      switch (DateTime.now().hour) {
        < 11 => 'Desayuno',
        < 13 => 'Colación',
        < 17 => 'Comida',
        < 19 => 'Colación',
        _ => 'Cena',
      };
  late TimeOfDay time = widget.of == null ? TimeOfDay.now() : hourOf(widget.of!['time']);
  late List<Doc> items = [for (final i in widget.of?['items'] as List? ?? []) Doc.from(i)];

  Future<void> _save() async {
    if (items.isEmpty) return toast(context, 'Agrega al menos un alimento.', bad: true);
    await store.put('meals', widget.of?['id'] ?? newId(), {
      ...?widget.of,
      'day': iso(widget.day),
      'time': hourText(time),
      'name': name,
      'items': items,
      ...sumFoods(items).asDoc,
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = sumFoods(items),
        k = context.skin,
        names = {'Desayuno', 'Colación', 'Comida', 'Cena', name};
    return Screen(
      title: widget.of == null ? 'Agregar comida' : name,
      bottom: AppButton('Guardar comida', Icons.save_outlined, _save),
      actions: [
        if (widget.of != null)
          MoreMenu([
            MenuAction(Icons.delete_outline, 'Eliminar comida', () async {
              Navigator.pop(context);
              await store.remove('meals', widget.of!['id']);
            }, danger: true),
          ]),
      ],
      children: [
        OptionChips(
          value: name,
          options: [for (final n in names) (n, n)],
          onChanged: (v) => setState(() => name = v),
        ),
        const SizedBox(height: 8),
        DetailRow(
          'Hora',
          time.format(context),
          onTap: () async {
            final v = await showTimePicker(context: context, initialTime: time);
            if (v != null) setState(() => time = v);
          },
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(number(t.kcal), style: numStyle(40, color: k.ink)),
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 5),
              child: Text('kcal', style: TextStyle(color: k.muted)),
            ),
            const Spacer(),
            Padding(padding: const EdgeInsets.only(bottom: 5), child: MacroLine(t)),
          ],
        ),
        const SizedBox(height: 6),
        for (final (n, i) in items.indexed)
          ListRow(
            child: PortionRow(i, onStep: (by) => setState(() => changePortions(items, n, by))),
          ),
        const SizedBox(height: 14),
        AppButton('Agregar alimento', Icons.add, () async {
          final f = await push<Doc>(context, const FoodPicker());
          if (f != null) setState(() => items.add(portionOf(f)));
        }, look: ButtonLook.plain),
      ],
    );
  }
}
