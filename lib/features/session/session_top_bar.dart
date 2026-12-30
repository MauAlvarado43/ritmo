import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/link_button.dart';
import 'finish_session.dart';
import 'session.dart';

/// The time, and how to leave, pause and finish.
class SessionTopBar extends StatelessWidget {
  const SessionTopBar(this.session, {super.key});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin, paused = session.paused;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Volver sin terminar',
            icon: const Icon(Icons.keyboard_arrow_down),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            stopwatch(session.seconds),
            style: numStyle(21, color: paused ? skin.muted : skin.ink),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              session.name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: skin.muted),
            ),
          ),
          IconButton(
            tooltip: paused ? 'Seguir' : 'Pausar',
            icon: Icon(paused ? Icons.play_arrow : Icons.pause),
            onPressed: paused ? session.resume : session.pause,
          ),
          LinkButton('Terminar', Icons.stop, () => finishSession(context, session)),
        ],
      ),
    );
  }
}
