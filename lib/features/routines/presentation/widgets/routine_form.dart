import 'package:flutter/material.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/routines/domain/routine.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/form_page.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/data_badge.dart';
import 'package:fitness_local_first/ui/muscle_group_divider.dart';

import 'routine_exercise_editor_card.dart';

class RoutineForm extends StatefulWidget {
  const RoutineForm({super.key, this.editing, required this.onSave});
  final TrainingRoutine? editing;
  final Future<void> Function(String, List<RoutineExercise>) onSave;
  @override
  State<RoutineForm> createState() => _RoutineFormState();
}

class _DraftExercise {
  _DraftExercise(this.exercise);
  final key = UniqueKey();
  RoutineExercise exercise;
}

class _RoutineFormState extends State<RoutineForm> {
  late final name = TextEditingController(text: widget.editing?.name ?? '');
  late final rows = [
    for (final e in widget.editing?.exercises ?? <RoutineExercise>[])
      _DraftExercise(e),
  ];
  bool busy = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> edit([int? index]) async {
    final value = await showDialog<RoutineExercise>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RoutineExerciseForm(
        editing: index == null ? null : rows[index].exercise,
      ),
    );
    if (value != null && mounted) {
      setState(() {
        if (index == null) {
          rows.add(_DraftExercise(value));
        } else {
          rows[index].exercise = value;
        }
        error = null;
      });
    }
  }

  Future<void> save() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.onSave(name.text, rows.map((r) => r.exercise).toList());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => error = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void move(int from, int to) {
    if (busy || from == to || to < 0 || to >= rows.length) return;
    setState(() => rows.insert(to, rows.removeAt(from)));
  }

  Widget handle(int index) => ReorderableDelayedDragStartListener(
    key: Key('drag-routine-exercise-$index'),
    index: index,
    enabled: !busy,
    child: Semantics(
      label: 'Reordenar ${rows[index].exercise.name}',
      button: true,
      child: PopupMenuButton<int>(
        key: Key('move-routine-exercise-$index'),
        // The handle's drag recognizer owns long presses, rather than Tooltip.
        tooltip: '',
        enabled: !busy,
        onSelected: (delta) => move(index, index + delta),
        icon: const Icon(Icons.drag_handle),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: -1,
            enabled: index > 0,
            child: const Text('Subir ejercicio'),
          ),
          PopupMenuItem(
            value: 1,
            enabled: index < rows.length - 1,
            child: const Text('Bajar ejercicio'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => FormPage(
    title: Text(widget.editing == null ? 'Crear rutina' : 'Editar rutina'),
    content: CustomScrollView(
      key: const Key('routine-editor-scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: formScrollPadding,
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('routine-name'),
                  controller: name,
                  enabled: !busy,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la rutina',
                    hintText: 'Ej. Torso A',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Deja listas las series, repeticiones y cargas.',
                  style: TextStyle(color: muted),
                ),
                const SectionTitle('Ejercicios'),
                const Text(
                  'Mantén pulsado el asa para arrastrar, o tócala para subir o bajar.',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        SliverReorderableList(
          itemCount: rows.length,
          onReorderStart: (_) => FocusScope.of(context).unfocus(),
          onReorderItem: move,
          itemBuilder: (context, index) {
            final row = rows[index];
            return Column(
              key: row.key,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (index == 0 ||
                    rows[index - 1].exercise.group != row.exercise.group)
                  MuscleGroupDivider(row.exercise.group),
                RoutineExerciseEditorCard(
                  exercise: row.exercise,
                  index: index,
                  handle: handle(index),
                  onEdit: busy ? null : () => edit(index),
                  onRemove: busy
                      ? null
                      : () => setState(() => rows.removeAt(index)),
                ),
              ],
            );
          },
        ),
        SliverPadding(
          padding: const EdgeInsets.only(top: 16, bottom: 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  key: const Key('add-routine-exercise'),
                  onPressed: busy ? null : () => edit(),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar ejercicio'),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        key: const Key('save-routine'),
        onPressed: busy ? null : save,
        child: Text(busy ? 'Guardando…' : 'Guardar rutina'),
      ),
    ],
  );
}

class RoutineExerciseForm extends StatefulWidget {
  const RoutineExerciseForm({super.key, this.editing});
  final RoutineExercise? editing;
  @override
  State<RoutineExerciseForm> createState() => _RoutineExerciseFormState();
}

class _RoutineExerciseFormState extends State<RoutineExerciseForm> {
  late final name = TextEditingController(text: widget.editing?.name ?? '');
  late final sets = TextEditingController(text: '${widget.editing?.sets ?? 4}');
  late final reps = TextEditingController(
    text: '${widget.editing?.reps ?? 12}',
  );
  late final load = TextEditingController(
    text: formatLb(widget.editing?.milliLb ?? 0),
  );
  late String group = widget.editing?.group ?? 'Pecho';
  String? error;
  @override
  void dispose() {
    for (final c in [name, sets, reps, load]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: const Text('Tu ejercicio'),
    content: SingleChildScrollView(
      padding: formScrollPadding,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('routine-exercise-name'),
            controller: name,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Ejercicio',
              hintText: 'Ej. Press de banca',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: group,
            decoration: const InputDecoration(labelText: 'Grupo muscular'),
            items: [
              for (final g in muscleGroups)
                DropdownMenuItem(value: g, child: Text(g)),
            ],
            onChanged: (v) => setState(() => group = v!),
          ),
          const SizedBox(height: 18),
          TextField(
            key: const Key('routine-exercise-sets'),
            controller: sets,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Series esperadas'),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('routine-exercise-reps'),
            controller: reps,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Repeticiones por serie',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('routine-exercise-load'),
            controller: load,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Carga sugerida (lb)'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          Builder(
            builder: (_) {
              try {
                return Wrap(
                  children: [
                    DataBadge(
                      '≈ ${(parseMilliLb(load.text) / 1000 * .45359237).toStringAsFixed(2)} kg',
                      tone: BadgeTone.kilograms,
                    ),
                  ],
                );
              } catch (_) {
                return const Text(
                  'Escribe una carga válida en lb.',
                  style: TextStyle(color: muted),
                );
              }
            },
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
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        key: const Key('save-routine-exercise'),
        onPressed: () {
          try {
            final e = RoutineExercise(
              id: widget.editing?.id,
              name: name.text,
              group: group,
              sets: int.tryParse(sets.text) ?? 0,
              reps: int.tryParse(reps.text) ?? 0,
              milliLb: parseMilliLb(load.text),
            );
            e.validate();
            Navigator.pop(context, e);
          } catch (e) {
            setState(() => error = errorMessage(e));
          }
        },
        child: const Text('Guardar ejercicio'),
      ),
    ],
  );
}
