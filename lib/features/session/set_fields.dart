import 'package:flutter/material.dart';

import '../../ui/widgets/number_stepper.dart';
import 'session_exercise.dart';
import 'set_values.dart';

/// The numbers of a set, with their buttons: weight and repetitions, or seconds.
class SetFields extends StatelessWidget {
  const SetFields({
    super.key,
    required this.values,
    required this.timed,
    required this.onChanged,
    this.weightStep = 2.5,
  });
  final SetValues values;
  final bool timed;
  final num weightStep;
  final ValueChanged<SetValues> onChanged;

  @override
  Widget build(BuildContext context) => timed
      ? NumberStepper(
          value: values.seconds ?? 40,
          step: 5,
          unit: 'segundos',
          min: 5,
          max: 3600,
          onChanged: (v) => onChanged(values.copyWith(seconds: v.round())),
        )
      : Row(
          children: [
            Expanded(
              child: NumberStepper(
                value: values.lb ?? 0,
                step: weightStep,
                unit: 'lb',
                onChanged: (v) => onChanged(values.copyWith(lb: v)),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: NumberStepper(
                value: values.reps ?? 10,
                step: 1,
                unit: 'reps',
                min: 1,
                max: 200,
                onChanged: (v) => onChanged(values.copyWith(reps: v.round())),
              ),
            ),
          ],
        );
}
