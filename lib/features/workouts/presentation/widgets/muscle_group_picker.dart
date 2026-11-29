import 'package:flutter/material.dart';
import 'package:fitness_local_first/domain/workout.dart';

class MuscleGroupPicker extends StatelessWidget {
  const MuscleGroupPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Grupos de esta sesión',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 6),
      const Text(
        'Puedes elegir varios. Cada ejercicio conserva su propio grupo.',
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final group in muscleGroups)
            FilterChip(
              key: Key('muscle-$group'),
              label: Text(group),
              selected: selected.contains(group),
              onSelected: !enabled
                  ? null
                  : (included) {
                      final next = Set<String>.of(selected);
                      if (included) {
                        if (group == 'General') {
                          next.clear();
                        } else {
                          next.remove('General');
                        }
                        next.add(group);
                      } else {
                        next.remove(group);
                      }
                      if (next.isEmpty) next.add('General');
                      onChanged(next);
                    },
            ),
        ],
      ),
    ],
  );
}
