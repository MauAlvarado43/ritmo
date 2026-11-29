import 'package:flutter/material.dart';

import 'package:fitness_local_first/ui/palette.dart';

/// Marks a change of group without sorting or moving the exercises.
class MuscleGroupDivider extends StatelessWidget {
  const MuscleGroupDivider(this.group, {super.key});
  final String group;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(
        children: [
          Flexible(
            child: Text(
              group,
              style: const TextStyle(
                color: primary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(child: Divider(color: Color(0xFF51415F))),
        ],
      ),
    ),
  );
}
