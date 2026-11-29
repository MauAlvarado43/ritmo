import 'package:fitness_local_first/ui/form_page.dart';
import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/weights.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/ui/async_action.dart';

class SetDialog extends StatefulWidget {
  const SetDialog({
    super.key,
    required this.exerciseName,
    required this.onSave,
    this.lastSet,
  });
  final String exerciseName;
  final Future<void> Function(int repetitions, int grams) onSave;
  final RecordedSet? lastSet;
  @override
  State<SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<SetDialog> {
  final _reps = TextEditingController();
  final _weight = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    final last = widget.lastSet;
    if (last != null) {
      _reps.text = '${last.repetitions}';
      _weight.text = formatLb(last.loadMilliLb);
    }
  }

  @override
  void dispose() {
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final reps = int.parse(_reps.text.trim());
    final grams = parseMilliLb(_weight.text);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(reps, grams);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: FormPage(
      title: const Text('Registrar serie'),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.exerciseName),
              if (widget.lastSet != null)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Última serie como sugerencia. Ajusta lo que hiciste hoy.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('reps-input'),
                controller: _reps,
                autofocus: true,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Repeticiones'),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  return n == null || n < 1 || n > 1000
                      ? 'Ingresa entre 1 y 1000 repeticiones.'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('weight-input'),
                controller: _weight,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Carga (lb)',
                  helperText: kgEquivalent(_weight.text),
                ),
                validator: (v) {
                  try {
                    parseMilliLb(v ?? '');
                    return null;
                  } on AppFailure catch (e) {
                    return e.message;
                  }
                },
                onFieldSubmitted: (_) => _save(),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Guardando…' : 'Guardar serie'),
        ),
      ],
    ),
  );
}
