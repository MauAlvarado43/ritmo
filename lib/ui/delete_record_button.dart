import 'package:flutter/material.dart';

import 'package:fitness_local_first/ui/async_action.dart';

/// Individual deletion always identifies the record before changing storage.
class DeleteRecordButton extends StatefulWidget {
  const DeleteRecordButton({
    super.key,
    required this.kind,
    required this.name,
    required this.onDelete,
    this.consequence =
        'Se eliminará este registro del historial y de las estadísticas.',
    this.enabled = true,
  });
  final String kind, name, consequence;
  final Future<void> Function() onDelete;
  final bool enabled;

  @override
  State<DeleteRecordButton> createState() => _DeleteRecordButtonState();
}

class _DeleteRecordButtonState extends State<DeleteRecordButton> {
  bool busy = false;

  Future<void> remove() async {
    if (busy) return;
    setState(() => busy = true);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('¿Eliminar ${widget.kind}?'),
        content: Text('${widget.name}\n\n${widget.consequence}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirm-delete-record'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (accepted == true) {
      await runUiAction(context, widget.onDelete);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Eliminar ${widget.kind}',
    onPressed: busy || !widget.enabled ? null : remove,
    icon: const Icon(Icons.delete_outline),
  );
}
