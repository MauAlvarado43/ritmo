import 'package:fitness_local_first/ui/form_page.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/nutrition.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/features/nutrition/data/food_repository.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/food_library.dart';

class MealDialog extends StatefulWidget {
  const MealDialog({
    super.key,
    required this.day,
    required this.onSave,
    this.menu,
    this.meal,
    this.template = false,
    this.planned = false,
    this.initialFood,
  });
  final DateTime day;
  final MealMenu? menu;
  final MealEntry? meal;
  final bool template, planned;
  final Food? initialFood;
  final Future<void> Function(
    String day,
    String name,
    String description,
    int kcal,
    String type,
    bool eaten,
    bool template,
    int minuteOfDay,
    List<FoodPortion> components,
  )
  onSave;
  @override
  State<MealDialog> createState() => _MealDialogState();
}

class _MealDialogState extends State<MealDialog> {
  final name = TextEditingController(),
      description = TextEditingController(),
      kcal = TextEditingController(),
      protein = TextEditingController(),
      carbs = TextEditingController(),
      fat = TextEditingController();
  final form = GlobalKey<FormState>();
  late DateTime day = widget.meal == null
      ? widget.day
      : parseDay(widget.meal!.performedOn);
  late String type = widget.meal?.mealType ?? widget.menu?.mealType ?? 'Comida';
  late bool eaten = widget.meal == null
      ? !widget.planned
      : widget.meal!.status == 'eaten';
  bool busy = false;
  String? error;
  late TimeOfDay time = widget.meal?.minuteOfDay == null
      ? TimeOfDay.now()
      : TimeOfDay(
          hour: widget.meal!.minuteOfDay! ~/ 60,
          minute: widget.meal!.minuteOfDay! % 60,
        );
  late List<FoodPortion> components = widget.initialFood != null
      ? [FoodRepository.portion(widget.initialFood!)]
      : FoodPortion.decode(
          widget.meal?.componentsJson ?? widget.menu?.componentsJson ?? '[]',
        );
  bool get simple =>
      components.isEmpty ||
      (components.length == 1 && components.first.foodId.startsWith('manual:'));
  @override
  void initState() {
    super.initState();
    name.text =
        widget.meal?.name ??
        widget.menu?.name ??
        widget.initialFood?.name ??
        '';
    description.text =
        widget.meal?.description ?? widget.menu?.description ?? '';
    final value =
        widget.meal?.kcal ?? widget.menu?.kcal ?? widget.initialFood?.kcal;
    if (value != null) kcal.text = '$value';
    if (simple && components.isNotEmpty) {
      String macro(int? v) => v == null ? '' : (v / 1000).toString();
      protein.text = macro(components.first.proteinMilliG);
      carbs.text = macro(components.first.carbsMilliG);
      fat.text = macro(components.first.fatMilliG);
    }
  }

  void recalculate() {
    kcal.text = '${components.fold(0, (n, p) => n + p.kcal)}';
  }

  Future<void> addFood() async {
    final food = await showDialog<Food>(
      context: context,
      builder: (pickerContext) => FormPage(
        title: const Text('Elegir alimento'),
        content: SingleChildScrollView(
          padding: formScrollPadding,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: FoodLibrary(
            selectionOnly: true,
            onSelect: (f) => Navigator.pop(pickerContext, f),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(pickerContext),
            child: const Text('Volver'),
          ),
        ],
      ),
    );
    if (food != null && mounted) {
      setState(() {
        components.add(FoodRepository.portion(food));
        recalculate();
      });
    }
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    kcal.dispose();
    protein.dispose();
    carbs.dispose();
    fat.dispose();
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
      var parts = components;
      if (simple &&
          (parts.isNotEmpty ||
              [protein, carbs, fat].any((c) => c.text.trim().isNotEmpty))) {
        parts = [
          FoodPortion(
            foodId: parts.firstOrNull?.foodId ?? 'manual:${const Uuid().v4()}',
            name: name.text,
            serving: '1 porción',
            kcalPerServing: int.parse(kcal.text.trim()),
            proteinMilliG: parseMacro(protein.text),
            carbsMilliG: parseMacro(carbs.text),
            fatMilliG: parseMacro(fat.text),
          ),
        ];
      }
      await widget.onSave(
        dateKey(day),
        name.text,
        description.text,
        int.parse(kcal.text.trim()),
        type,
        eaten,
        widget.template,
        time.hour * 60 + time.minute,
        parts,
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
      title: Text(widget.template ? 'Tu menú' : 'Registrar comida'),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('meal-name'),
                controller: name,
                maxLength: 100,
                enabled: !busy,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ej. Pollo con arroz',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Escribe un nombre.' : null,
              ),
              TextFormField(
                key: const Key('meal-description'),
                controller: description,
                maxLength: 2000,
                maxLines: 3,
                enabled: !busy,
                decoration: const InputDecoration(
                  labelText: 'Alimentos y porciones',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('meal-kcal'),
                controller: kcal,
                enabled: !busy && simple,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'kcal de la comida',
                ),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  return n == null || n < 0 || n > 20000
                      ? 'Ingresa 0–20000 kcal.'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              if (simple) ...[
                for (final field in [
                  (protein, 'Proteína (g)', 'meal-protein'),
                  (carbs, 'Carbohidratos (g)', 'meal-carbs'),
                  (fat, 'Grasas (g)', 'meal-fat'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: TextField(
                      key: Key(field.$3),
                      controller: field.$1,
                      enabled: !busy,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: field.$2,
                        hintText: 'Opcional · sin dato si se deja vacío',
                      ),
                    ),
                  ),
              ],
              OutlinedButton.icon(
                onPressed: busy ? null : addFood,
                icon: const Icon(Icons.kitchen_outlined),
                label: const Text('Añadir del banco de alimentos'),
              ),
              for (var i = 0; i < components.length; i++)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          components[i].name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${components[i].serving} · ${components[i].kcal} kcal',
                        ),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Media porción menos',
                              onPressed:
                                  busy || components[i].quantityMilli == 500
                                  ? null
                                  : () => setState(() {
                                      components[i] = components[i]
                                          .withQuantity(
                                            components[i].quantityMilli - 500,
                                          );
                                      recalculate();
                                    }),
                              icon: const Icon(Icons.remove),
                            ),
                            Text('${components[i].quantityLabel} porciones'),
                            IconButton(
                              tooltip: 'Media porción más',
                              onPressed:
                                  busy || components[i].quantityMilli == 100000
                                  ? null
                                  : () => setState(() {
                                      components[i] = components[i]
                                          .withQuantity(
                                            components[i].quantityMilli + 500,
                                          );
                                      recalculate();
                                    }),
                              icon: const Icon(Icons.add),
                            ),
                            IconButton(
                              tooltip: 'Quitar alimento',
                              onPressed: busy
                                  ? null
                                  : () => setState(() {
                                      components.removeAt(i);
                                      recalculate();
                                    }),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              if (components.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Las kcal se calculan con las porciones elegidas y tus valores guardados.',
                  ),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Tipo de comida'),
                items: mealTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: busy ? null : (v) => setState(() => type = v!),
              ),
              if (!widget.template) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('meal-time'),
                  onPressed: busy
                      ? null
                      : () async {
                          final value = await showTimePicker(
                            context: context,
                            initialTime: time,
                            initialEntryMode: TimePickerEntryMode.input,
                          );
                          if (value != null && mounted) {
                            setState(() => time = value);
                          }
                        },
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    'Hora: ${minuteLabel(time.hour * 60 + time.minute)}',
                  ),
                ),
                TextButton.icon(
                  onPressed: busy
                      ? null
                      : () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: day,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (d != null && mounted) setState(() => day = d);
                        },
                  icon: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(dayLabel(dateKey(day))),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ya lo comí'),
                  value: eaten,
                  onChanged: busy ? null : (v) => setState(() => eaten = v),
                ),
              ],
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
          child: Text(
            busy
                ? 'Guardando…'
                : widget.template
                ? 'Guardar menú'
                : 'Guardar comida',
          ),
        ),
      ],
    ),
  );
}
