import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/domain/bmi.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/settings/application/providers.dart';
import 'package:fitness_local_first/features/body/application/providers.dart';
import 'package:fitness_local_first/ui/design.dart';

class BmiCard extends ConsumerWidget {
  const BmiCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final height = ref.watch(personalSettingsProvider).value?.heightMm;
    final weights = (ref.watch(bodyMeasurementsProvider).value ?? [])
        .where(
          (r) =>
              r.weightGrams != null &&
              r.day.compareTo(dateKey(DateTime.now())) <= 0,
        )
        .toList();
    final weight = weights.firstOrNull;
    final bmi = bodyMassIndex(weight?.weightGrams, height);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bmi == null
                  ? 'IMC · faltan datos'
                  : 'IMC · ${bmi.toStringAsFixed(1).replaceAll('.', ',')}',
              style: const TextStyle(
                fontSize: 24,
                color: primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              bmi == null
                  ? 'Registra tu peso y la altura de tu perfil.'
                  : 'Con tu peso del ${dayLabel(weight!.day)} y la altura del perfil. Es una relación entre peso y altura; no mide composición corporal.',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            if (height == null)
              TextButton(
                onPressed: () => context.push('/settings'),
                child: const Text('Completar altura'),
              ),
          ],
        ),
      ),
    );
  }
}
