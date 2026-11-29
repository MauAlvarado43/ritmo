import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/features/wear/application/wear_sync.dart';
import 'package:fitness_local_first/ui/design.dart';

class WearSyncCard extends ConsumerWidget {
  const WearSyncCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(wearSyncProvider);
    final receipts = ref.watch(wearReceiptsProvider).value ?? [];
    final conflicts = receipts.where((r) => r.state == 'conflict');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.watch_outlined, color: primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tu reloj y tu teléfono',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              error ?? 'Rutinas y series se envían automáticamente. Puedes entrenar sin llevar el teléfono.',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            for (final r in conflicts) ...[
              const SizedBox(height: 12),
              Text(
                '“${(jsonDecode(r.payloadJson) as Map)['session']['title']}” espera porque hay otra sesión activa en este teléfono. Termina la local para conservar ambas.',
              ),
              TextButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('¿Descartar la sesión del reloj?'),
                      content: const Text(
                        'Se descartarán sus series. Puedes terminar la sesión del teléfono y conservar ambas en su lugar.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Conservar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Descartar del reloj'),
                        ),
                      ],
                    ),
                  );
                  if (yes == true) {
                    await ref.read(wearRepositoryProvider).discard(r.id);
                    await ref.read(wearSyncProvider.notifier).sync();
                  }
                },
                child: const Text('Descartar sesión del reloj'),
              ),
            ],
            if (receipts.any((r) => r.state == 'watch_active'))
              const Text(
                'Carrera en curso en el reloj. Aparecerá aquí cuando la finalices.',
                style: TextStyle(color: primary),
              ),
          ],
        ),
      ),
    );
  }
}
