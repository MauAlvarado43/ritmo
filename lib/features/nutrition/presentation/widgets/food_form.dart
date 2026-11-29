import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/features/nutrition/application/providers.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/ui/form_page.dart';
import 'package:fitness_local_first/ui/async_action.dart';

class FoodForm extends ConsumerStatefulWidget {
  const FoodForm({super.key, this.editing});
  final Food? editing;
  @override
  ConsumerState<FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends ConsumerState<FoodForm> {
  late final name = TextEditingController(text: widget.editing?.name ?? '');
  late final serving = TextEditingController(
    text: widget.editing?.serving ?? '',
  );
  late final kcal = TextEditingController(
    text: widget.editing == null ? '' : '${widget.editing!.kcal}',
  );
  late final protein = TextEditingController(
    text: macroLabel(widget.editing?.proteinMilliG),
  );
  late final carbs = TextEditingController(
    text: macroLabel(widget.editing?.carbsMilliG),
  );
  late final fat = TextEditingController(
    text: macroLabel(widget.editing?.fatMilliG),
  );
  final form = GlobalKey<FormState>();
  bool busy = false;
  String? error;
  @override
  void dispose() {
    for (final c in [name, serving, kcal, protein, carbs, fat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref
          .read(foodRepositoryProvider)
          .save(
            name.text,
            serving.text,
            int.parse(kcal.text),
            id: widget.editing?.id,
            protein: parseMacro(protein.text),
            carbs: parseMacro(carbs.text),
            fat: parseMacro(fat.text),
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

  Widget macro(TextEditingController c, String label) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: TextFormField(
      controller: c,
      enabled: !busy,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: '$label (g)',
        helperText: 'Opcional, por la porción indicada',
      ),
      validator: (v) {
        try {
          parseMacro(v ?? '');
          return null;
        } catch (e) {
          return errorMessage(e);
        }
      },
    ),
  );
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: FormPage(
      title: const Text('Tu alimento'),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('food-name'),
                controller: name,
                enabled: !busy,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Alimento'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Escribe un nombre.' : null,
              ),
              TextFormField(
                key: const Key('food-serving'),
                controller: serving,
                enabled: !busy,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Una porción equivale a',
                  hintText: 'Ej. 100 g, 1 pieza o 250 ml',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Indica la porción.' : null,
              ),
              TextFormField(
                key: const Key('food-kcal'),
                controller: kcal,
                enabled: !busy,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'kcal por porción',
                ),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return n == null || n < 0 || n > 20000
                      ? '0–20000 kcal'
                      : null;
                },
              ),
              macro(protein, 'Proteína'),
              macro(carbs, 'Carbohidratos'),
              macro(fat, 'Grasa'),
              const SizedBox(height: 16),
              const Text(
                'Usa los valores de la etiqueta o los que tú conozcas. Las kcal y macros se guardan tal como los indiques.',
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
          child: Text(busy ? 'Guardando…' : 'Guardar alimento'),
        ),
      ],
    ),
  );
}
