import 'package:flutter/material.dart';

import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/surface_card.dart';
import 'account_actions.dart';

/// For someone without a gym: they can look back, but not log.
class NoGymCard extends StatelessWidget {
  const NoGymCard({super.key});

  @override
  Widget build(BuildContext context) {
    final k = context.skin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'No estás en ningún gimnasio',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                ),
                Text(
                  'Tu historial sigue aquí. Para registrar entrenamientos, únete a un gimnasio con su código.',
                  style: TextStyle(color: k.muted),
                ),
                const SizedBox(height: 12),
                AppButton(
                  'Usar un código',
                  Icons.key_outlined,
                  () => joinGym(context),
                  small: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
