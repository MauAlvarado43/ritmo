import 'package:flutter/material.dart';

/// «08:05», as it is stored.
String hourText(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// The hour stored, or the current one if there is none.
TimeOfDay hourOf(Object? text) {
  final parts = '$text'.split(':');
  return parts.length == 2
      ? TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]))
      : TimeOfDay.now();
}
