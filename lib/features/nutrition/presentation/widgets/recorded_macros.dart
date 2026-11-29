import 'package:flutter/material.dart';
import 'package:fitness_local_first/features/nutrition/domain/food_portion.dart';
import 'package:fitness_local_first/ui/design.dart';

class RecordedMacros extends StatelessWidget {
  const RecordedMacros({super.key, required this.portions});
  final List<FoodPortion> portions;
  @override
  Widget build(BuildContext context) {
    if (portions.isEmpty) return const SizedBox.shrink();
    final getters = <String, int? Function(FoodPortion)>{
      'Proteína': (p) => p.proteinMilliG,
      'Carbos': (p) => p.carbsMilliG,
      'Grasa': (p) => p.fatMilliG,
    };
    final labels = <String>[];
    for (final entry in getters.entries) {
      final known = portions.where((p) => entry.value(p) != null).toList();
      if (known.isNotEmpty) {
        labels.add(
          '${entry.key}: ${macroLabel(known.fold<int>(0, (n, p) => n + p.scale(entry.value(p)!)))} g${known.length == portions.length ? '' : ' (parcial)'}',
        );
      }
    }
    if (labels.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        'Macros registrados · ${labels.join(' · ')}',
        style: const TextStyle(color: muted, fontSize: 12),
      ),
    );
  }
}
