import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/workouts/domain/training_guide.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/data_badge.dart';
import 'package:fitness_local_first/ui/form_page.dart';

class QuickSetRecorder extends ConsumerStatefulWidget {
  const QuickSetRecorder({
    super.key,
    required this.workout,
    required this.guide,
    required this.onSaved,
    required this.onChange,
  });
  final Workout workout;
  final TrainingGuide guide;
  final VoidCallback onSaved, onChange;
  @override
  ConsumerState<QuickSetRecorder> createState() => _QuickSetRecorderState();
}

class _QuickSetRecorderState extends ConsumerState<QuickSetRecorder> {
  late final reps = TextEditingController(text: '${widget.guide.repetitions}');
  late int milliLb = widget.guide.milliLb;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    reps.dispose();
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
          .read(trainingGuideRepositoryProvider)
          .saveSet(widget.workout.id, int.tryParse(reps.text) ?? 0, milliLb);
      widget.onSaved();
    } catch (e) {
      if (mounted) setState(() => error = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> load() async {
    final value = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LoadForm(milliLb),
    );
    if (value != null && mounted) setState(() => milliLb = value);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.workout.exercises.firstWhere(
      (e) => e.id == widget.guide.selectedId,
    );
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  e.muscleGroup,
                  style: const TextStyle(color: primary, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  e.name,
                  style: const TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  widget.guide.extra
                      ? 'Serie extra'
                      : 'Serie ${e.sets.length + 1}${e.targetSets == null ? '' : ' de ${e.targetSets}'}',
                  style: const TextStyle(color: primary),
                ),
                if (e.targetSets != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (var i = 0; i < e.targetSets!; i++)
                          Container(
                            width: 18,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i < e.sets.length
                                  ? primary
                                  : muted.withValues(alpha: .2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          'REPETICIONES HECHAS',
                          style: TextStyle(
                            color: muted,
                            fontSize: 11,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            IconButton.filledTonal(
                              tooltip: 'Una repetición menos',
                              onPressed: busy
                                  ? null
                                  : () => setState(
                                      () => reps.text =
                                          '${((int.tryParse(reps.text) ?? 1) - 1).clamp(1, 1000)}',
                                    ),
                              icon: const Icon(Icons.remove),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                key: const Key('quick-reps'),
                                controller: reps,
                                enabled: !busy,
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton.filled(
                              tooltip: 'Contar una repetición',
                              onPressed: busy
                                  ? null
                                  : () => setState(
                                      () => reps.text =
                                          '${((int.tryParse(reps.text) ?? 0) + 1).clamp(1, 1000)}',
                                    ),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Valores sugeridos; confirma lo que hiciste.',
                          style: TextStyle(color: muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  key: const Key('adjust-load'),
                  onTap: busy ? null : load,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: formScrollPadding,
                    child: Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: [
                              DataBadge(
                                '${formatLb(milliLb)} lb',
                                tone: BadgeTone.pounds,
                              ),
                              DataBadge(
                                '≈ ${formatKg(milliLbToGrams(milliLb))} kg',
                                tone: BadgeTone.kilograms,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Cambiar',
                          style: TextStyle(color: primary, fontSize: 12),
                        ),
                        const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: primary,
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: busy ? null : widget.onChange,
                  icon: const Icon(Icons.fitness_center),
                  label: const Text('Cambiar ejercicio'),
                ),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('quick-save-set'),
              onPressed: busy ? null : save,
              icon: const Icon(Icons.check),
              label: Text(busy ? 'Guardando…' : 'Guardar serie'),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadForm extends StatefulWidget {
  const _LoadForm(this.value);
  final int value;
  @override
  State<_LoadForm> createState() => _LoadFormState();
}

class _LoadFormState extends State<_LoadForm> {
  late final controller = TextEditingController(text: formatLb(widget.value));
  String? error;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: const Text('Ajustar carga'),
    content: SingleChildScrollView(
      padding: formScrollPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('quick-load'),
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Carga (lb)',
              helperText: kgEquivalent(controller.text),
            ),
            onChanged: (_) => setState(() {}),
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
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          try {
            Navigator.pop(context, parseMilliLb(controller.text));
          } catch (e) {
            setState(() => error = errorMessage(e));
          }
        },
        child: const Text('Aplicar carga'),
      ),
    ],
  );
}
