import 'package:flutter/material.dart';

import 'package:fitness_local_first/domain/failures.dart';

String errorMessage(Object error) => error is AppFailure
    ? error.message
    : 'No se pudo guardar. Revisa el espacio disponible e inténtalo de nuevo.';

/// Runs a UI action and shows a recoverable failure while its context is alive.
Future<void> runUiAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }
}
