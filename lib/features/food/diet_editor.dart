import 'package:flutter/material.dart';

import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/screen.dart';
import 'diet_draft.dart';
import 'diet_meal_card.dart';
import 'diet_targets.dart';

/// One's own diet: the one that shows up in Comida to check off, and the day's targets.
void editMyDiet(BuildContext context, [Doc? of]) =>
    push(context, DietEditor(of: of, onSave: store.saveDiet));

/// Writes a diet: the day's targets and, if wanted, each meal with its foods.
class DietEditor extends StatefulWidget {
  const DietEditor({super.key, this.of, required this.onSave});
  final Doc? of;
  final Future<void> Function(Doc) onSave;
  @override
  State<DietEditor> createState() => _DietEditorState();
}

class _DietEditorState extends State<DietEditor> {
  late final _name = TextEditingController(text: widget.of?['name']),
      _notes = TextEditingController(text: widget.of?['notes']);
  late final _targets = {
    for (final k in ['kcal', 'protein', 'carbs', 'fat'])
      k: TextEditingController(text: _draft.targetOf(k)),
  };
  late final _draft = DietDraft(widget.of);

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return toast(context, 'Ponle nombre a la dieta.', bad: true);
    final diet = _draft.build(
      name: _name.text,
      notes: _notes.text,
      targets: _targets.map((k, c) => MapEntry(k, c.text)),
    );
    final saved = await attempt(context, () => widget.onSave(diet), done: 'Dieta guardada');
    if (saved && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: widget.of == null ? 'Nueva dieta' : 'Editar dieta',
    bottom: AppButton('Guardar dieta', Icons.save_outlined, _save),
    children: [
      LabeledField(
        'Nombre',
        child: TextField(
          key: const Key('diet-name'),
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
        ),
      ),
      LabeledField(
        'Metas del día',
        hint: 'Si las dejas vacías se usa la suma de las comidas.',
        child: DietTargets(_targets, total: _draft.total),
      ),
      for (final (i, meal) in _draft.meals.indexed)
        DietMealCard(
          meal,
          onChanged: () => setState(() {}),
          onRemove: () => setState(() => _draft.meals.removeAt(i)),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: LinkButton('Agregar comida', Icons.add, () => setState(_draft.addMeal)),
      ),
      const SizedBox(height: 14),
      LabeledField('Notas', child: TextField(controller: _notes, maxLines: 3, maxLength: 1000)),
    ],
  );
}
