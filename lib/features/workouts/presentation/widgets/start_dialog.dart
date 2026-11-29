import 'package:fitness_local_first/ui/form_page.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/muscle_group_picker.dart';
import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/ui/async_action.dart';

class StartWorkoutDialog extends StatefulWidget {
  const StartWorkoutDialog({
    super.key,
    required this.day,
    required this.onSave,
    this.initialFocus = 'General',
    this.onUseRoutine,
  });
  final DateTime day;
  final String initialFocus;
  final Future<bool> Function(DateTime day)? onUseRoutine;
  final Future<void> Function(String name, DateTime day, String focus) onSave;
  @override
  State<StartWorkoutDialog> createState() => _StartWorkoutDialogState();
}

class _StartWorkoutDialogState extends State<StartWorkoutDialog> {
  final name = TextEditingController();
  final form = GlobalKey<FormState>();
  late DateTime day = widget.day;
  late Set<String> groups = {widget.initialFocus};
  bool busy = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.onSave(
        name.text,
        day,
        muscleGroups.where(groups.contains).join(' + '),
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

  Future<void> useRoutine() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final saved = await widget.onUseRoutine!(day);
      if (!mounted) return;
      if (saved) {
        Navigator.pop(context, true);
      } else {
        setState(() => busy = false);
      }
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
      title: const Text('Nuevo entrenamiento'),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.onUseRoutine != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('use-routine'),
                    onPressed: busy ? null : useRoutine,
                    icon: const Icon(Icons.playlist_play),
                    label: const Text('Usar una rutina'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Para ${dayLabel(dateKey(day))}. También puedes crear una sesión libre abajo.',
                ),
                const Divider(height: 32),
              ],
              TextFormField(
                key: const Key('name-input'),
                controller: name,
                autofocus: widget.onUseRoutine == null,
                maxLength: 100,
                enabled: !busy,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la sesión',
                  hintText: 'Ej. Pecho + tríceps',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Escribe un nombre.' : null,
              ),
              const SizedBox(height: 12),
              MuscleGroupPicker(
                selected: groups,
                enabled: !busy,
                onChanged: (v) => setState(() => groups = v),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: day,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null && mounted) {
                          setState(() => day = picked);
                        }
                      },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('${dayLabel(dateKey(day))} de ${day.year}'),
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
          child: Text(busy ? 'Guardando…' : 'Iniciar'),
        ),
      ],
    ),
  );
}
