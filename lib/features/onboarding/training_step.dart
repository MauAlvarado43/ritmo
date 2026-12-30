import 'package:flutter/material.dart';

import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/nav_card.dart';
import '../../ui/widgets/navigation.dart';
import '../coaching/coach_picker.dart';

/// With a coach, who has to accept, or on one's own.
class TrainingStep extends StatelessWidget {
  const TrainingStep({super.key, required this.onDone});
  final Future<void> Function() onDone;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text('¿Cómo quieres entrenar?', style: numStyle(34, color: context.skin.ink)),
      const SizedBox(height: 18),
      NavCard(
        Icons.sports,
        'Con un coach',
        'Él o ella te hace la rutina. Le mandas una solicitud y espera su respuesta.',
        onTap: () async {
          final sent = await push<bool>(context, const CoachPickerScreen());
          if (sent == true) await onDone();
        },
      ),
      const SizedBox(height: 12),
      NavCard(
        Icons.person_outline,
        'Por mi cuenta',
        'Armas tus rutinas o copias las del gimnasio. Puedes pedir coach cuando quieras.',
        onTap: onDone,
      ),
    ],
  );
}
