import 'package:flutter/material.dart';

class PeriodChips extends StatelessWidget {
  const PeriodChips({super.key, required this.days, required this.onChanged});
  final int days;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final value in [7, 30, 90, 0])
        ChoiceChip(
          label: Text(value == 0 ? 'Todo' : '$value días'),
          selected: days == value,
          onSelected: (_) => onChanged(value),
        ),
    ],
  );
}
