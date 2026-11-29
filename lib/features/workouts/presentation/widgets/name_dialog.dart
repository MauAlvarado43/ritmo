import 'package:fitness_local_first/ui/form_page.dart';
import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/validation.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/ui/async_action.dart';

class NameDialog extends StatefulWidget {
  const NameDialog({
    super.key,
    required this.title,
    required this.label,
    required this.hint,
    required this.submitLabel,
    required this.onSave,
    this.onGroupSave,
    this.initialGroup = 'General',
  });
  final String title;
  final String label;
  final String hint;
  final String submitLabel;
  final Future<void> Function(String name) onSave;
  final Future<void> Function(String name, String group)? onGroupSave;
  final String initialGroup;
  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;
  late String _group = widget.initialGroup;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (widget.onGroupSave != null) {
        await widget.onGroupSave!(_name.text, _group);
      } else {
        await widget.onSave(_name.text);
      }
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
      title: Text(widget.title),
      content: SingleChildScrollView(
        padding: formScrollPadding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const Key('name-input'),
                controller: _name,
                autofocus: true,
                maxLength: 100,
                enabled: !_saving,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: widget.label,
                  hintText: widget.hint,
                ),
                validator: (v) {
                  try {
                    validateName(v ?? '', widget.label);
                    return null;
                  } on AppFailure catch (e) {
                    return e.message;
                  }
                },
                onFieldSubmitted: (_) => _save(),
              ),
              if (widget.onGroupSave != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: DropdownButtonFormField<String>(
                    initialValue: _group,
                    decoration: const InputDecoration(
                      labelText: 'Grupo muscular',
                    ),
                    items: muscleGroups
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (g) => setState(() => _group = g!),
                  ),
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
          child: Text(_saving ? 'Guardando…' : widget.submitLabel),
        ),
      ],
    ),
  );
}
