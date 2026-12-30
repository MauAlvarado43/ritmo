import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../devices/devices.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/section_title.dart';
import 'goals_screen.dart';
import 'watch_sheet.dart';

/// Targets, watch and Health Connect.
class TrainingSettings extends LiveWidget {
  const TrainingSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Ajustes'),
        DetailRow(
          'Metas',
          '${store.goals['weekly_workouts']} días, ${number(store.goals['kcal'])} kcal',
          onTap: () => push(context, const GoalsScreen()),
        ),
        DetailRow(
          'Reloj',
          devices.watchNearby == true
              ? 'Conectado'
              : store.value('watch_at') != null
              ? 'Última vez: ${ago(at(store.value('watch_at'))).toLowerCase()}'
              : 'Sin conectar',
          onTap: () => showWatchHelp(context),
        ),
        if (devices.healthAvailable)
          DetailRow(
            'Samsung Health y otras',
            devices.healthGranted.isEmpty ? 'Conectar' : 'Conectado',
            onTap: () => attempt(
              context,
              devices.healthGranted.isEmpty ? devices.askHealth : devices.openHealth,
            ),
          ),
      ],
    );
  }
}
