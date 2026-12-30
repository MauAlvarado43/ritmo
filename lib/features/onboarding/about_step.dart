import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/segmented_control.dart';
import '../../ui/widgets/sheets.dart';

/// The facts that the estimates need. All of them can wait.
class AboutStep extends StatefulWidget {
  const AboutStep({super.key, required this.onDone});
  final Future<void> Function() onDone;
  @override
  State<AboutStep> createState() => _AboutStepState();
}

class _AboutStepState extends State<AboutStep> {
  final _name = TextEditingController(text: store.user['name']);
  String? _sex = store.user['sex'];
  DateTime? _born = store.user['birth_date'] == null ? null : parseDay(store.user['birth_date']);
  num? _height = store.user['height_cm'], _weight;
  String _goal = '';
  int _weekly = 4;

  Future<void> _save() async {
    await store.saveProfile({
      if (Config.local && _name.text.trim().isNotEmpty) 'name': _name.text.trim(),
      'sex': ?_sex,
      'birth_date': ?(_born == null ? null : iso(_born!)),
      'height_cm': ?_height,
      if (_goal.isNotEmpty) 'goal': _goal,
    });
    await store.saveGoals({'weekly_workouts': _weekly});
    if (_weight != null) {
      await store.put('measurements', newId(), {
        'day': iso(today),
        'weight_kg': _weight,
        'source': 'manual',
      });
    }
    await widget.onDone();
  }

  Future<void> _askBirth() async {
    final day = await showDatePicker(
      context: context,
      initialDate: _born ?? DateTime(1998),
      firstDate: DateTime(1920),
      lastDate: addDays(today, -365 * 12),
    );
    if (day != null) setState(() => _born = day);
  }

  Future<void> _askHeight() async {
    final cm = await askNumber(context, 'estatura', _height ?? 170, unit: 'cm');
    if (cm != null && cm >= 80 && cm <= 250) setState(() => _height = cm);
  }

  Future<void> _askWeight() async {
    final kg = await askNumber(context, 'peso', _weight ?? 70, unit: 'kg');
    if (kg != null && kg >= 20 && kg <= 400) setState(() => _weight = kg);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Sobre ti', style: numStyle(34, color: context.skin.ink)),
            const SizedBox(height: 6),
            Text(
              'Sirve para calcular tu IMC, tu grasa y tus calorías. Puedes dejarlo para después.',
              style: TextStyle(color: context.skin.muted),
            ),
            const SizedBox(height: 22),
            if (Config.local)
              LabeledField(
                'Nombre',
                child: TextField(controller: _name, textCapitalization: TextCapitalization.words),
              ),
            LabeledField(
              'Cuerpo',
              child: SegmentedControl<String?>(
                value: _sex,
                options: const [('f', 'Mujer'), ('m', 'Hombre')],
                onChanged: (v) => setState(() => _sex = v),
              ),
            ),
            LabeledField(
              'Qué buscas',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final goal in const ['Ganar músculo', 'Bajar grasa', 'Fuerza', 'Salud'])
                    _GoalChip(goal, on: _goal == goal, onTap: () => setState(() => _goal = goal)),
                ],
              ),
            ),
            LabeledField(
              'Días por semana',
              child: SegmentedControl<int>(
                value: _weekly,
                options: [for (var n = 2; n <= 6; n++) (n, '$n')],
                onChanged: (v) => setState(() => _weekly = v),
              ),
            ),
            DetailRow(
              'Fecha de nacimiento',
              _born == null ? 'Elegir' : longDateYear(_born!),
              onTap: _askBirth,
            ),
            DetailRow(
              'Estatura',
              _height == null ? 'Escribir' : '${trim(_height)} cm',
              onTap: _askHeight,
            ),
            DetailRow(
              'Peso',
              _weight == null ? 'Escribir' : '${trim(_weight)} kg',
              onTap: _askWeight,
            ),
          ],
        ),
      ),
      BottomBar(child: AppButton('Continuar', Icons.arrow_forward, _save)),
    ],
  );
}

class _GoalChip extends StatelessWidget {
  const _GoalChip(this.text, {required this.on, required this.onTap});
  final String text;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(text),
    selected: on,
    showCheckmark: false,
    selectedColor: context.skin.ink,
    backgroundColor: context.skin.surface,
    side: BorderSide.none,
    labelStyle: TextStyle(
      color: on ? context.skin.bg : context.skin.ink,
      fontWeight: FontWeight.w500,
      fontFamily: 'Barlow',
      fontSize: 16,
    ),
    onSelected: (_) => onTap(),
  );
}
