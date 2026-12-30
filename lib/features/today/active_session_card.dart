import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/navigation.dart';
import '../session/session.dart';
import '../session/session_screen.dart';

class ActiveSessionCard extends LiveWidget {
  const ActiveSessionCard(this.a, {super.key});
  final Session a;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Entrenamiento en curso', style: TextStyle(color: context.skin.muted)),
        const SizedBox(height: 2),
        Text(a.name, style: numStyle(32, color: context.skin.ink)),
        const SizedBox(height: 4),
        Text('${plural(store.setsOf(a.id).length, 'serie', 'series')} hasta ahora'),
        const SizedBox(height: 16),
        AppButton('Seguir', Icons.play_arrow, () {
          push(context, const SessionScreen());
        }),
      ],
    ),
  );
}
