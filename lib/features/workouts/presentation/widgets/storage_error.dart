import 'package:flutter/material.dart';

class StorageError extends StatelessWidget {
  const StorageError({super.key, required this.retry});
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 40),
          const SizedBox(height: 12),
          const Text(
            'No se pudieron leer tus entrenamientos. Tus datos no se han borrado.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: retry, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}
