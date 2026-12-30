import 'package:flutter/material.dart';

import 'sheets.dart';

/// Asks before leaving a screen that has changes without saving.
class UnsavedGuard extends StatefulWidget {
  const UnsavedGuard({super.key, required this.dirty, required this.text, required this.child});
  final bool dirty;

  /// What would be lost.
  final String text;
  final Widget child;
  @override
  State<UnsavedGuard> createState() => _UnsavedGuardState();
}

class _UnsavedGuardState extends State<UnsavedGuard> {
  bool _leaving = false;

  Future<void> _ask() async {
    final sure = await confirm(
      context,
      title: '¿Salir sin guardar?',
      text: widget.text,
      action: 'Salir sin guardar',
      icon: Icons.close,
    );
    if (!sure || !mounted) return;
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !widget.dirty || _leaving,
    onPopInvokedWithResult: (done, _) {
      if (!done) _ask();
    },
    child: widget.child,
  );
}
