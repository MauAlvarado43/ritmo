import 'package:flutter/material.dart';

import '../../core/asked_tab.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/navigation.dart';
import '../routines/routine_editor.dart';
import '../session/start_session.dart';

class NoRoutineCard extends LiveWidget {
  const NoRoutineCard({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Arma tu primera rutina', style: numStyle(28, color: context.skin.ink)),
        const SizedBox(height: 6),
        Text(
          store.templates.isEmpty
              ? 'Elige los ejercicios y los días. También puedes entrenar sin rutina.'
              : 'Hazla desde cero o copia una de ${store.gym?['name'] ?? 'tu gimnasio'}.',
          style: TextStyle(color: context.skin.muted),
        ),
        const SizedBox(height: 16),
        AppButton('Crear rutina', Icons.add, () {
          push(context, const RoutineEditor());
        }),
        if (store.templates.isNotEmpty) ...[
          const SizedBox(height: 10),
          AppButton(
            'Ver las del gimnasio',
            Icons.assignment_outlined,
            () => askedTab.value = MemberTab.train,
            look: ButtonLook.plain,
          ),
        ],
        const SizedBox(height: 10),
        AppButton(
          'Entrenar sin rutina',
          Icons.play_arrow,
          () => startSession(context, null),
          look: ButtonLook.plain,
        ),
      ],
    ),
  );
}
