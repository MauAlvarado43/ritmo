import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/link_button.dart';
import 'session.dart';

/// How much rest is left, and the way to change it.
class RestBar extends StatelessWidget {
  const RestBar(this.session, this.seconds, {super.key});
  final Session session;
  final int seconds;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(Icons.timer_outlined, color: context.skin.link),
      const SizedBox(width: 8),
      Text(stopwatch(seconds), style: numStyle(26, color: context.skin.ink)),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          'de descanso',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: context.skin.muted),
        ),
      ),
      LinkButton('+15 s', Icons.add, () => session.addRest(15)),
      LinkButton('Saltar', Icons.skip_next, session.skipRest),
    ],
  );
}
