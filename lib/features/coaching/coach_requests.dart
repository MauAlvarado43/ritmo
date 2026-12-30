import 'package:flutter/material.dart';

import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/surface_card.dart';
import 'coach_links.dart';
import 'request_card.dart';

/// Invitations from a coach waiting for an answer, and the request one sent. Goes at the top of Hoy.
class CoachRequests extends LiveWidget {
  const CoachRequests({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final Map link in store.me['requests'] as List? ?? const [])
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: link['asked_by'] == 'member' ? _Sent(link) : _Invitation(link),
        ),
    ],
  );
}

class _Sent extends StatelessWidget {
  const _Sent(this.link);
  final Map link;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Row(
      children: [
        Icon(Icons.hourglass_empty, color: context.skin.muted),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            link['coach'] == null
                ? 'Tu gimnasio está buscando quién te entrene.'
                : '${link['coach']['name']} todavía no responde tu solicitud.',
          ),
        ),
        LinkButton(
          'Cancelar',
          Icons.close,
          () => attempt(context, () async {
            await answerCoachLink(link['id'], accept: false);
            await store.sync();
          }, done: 'Solicitud cancelada'),
        ),
      ],
    ),
  );
}

class _Invitation extends LiveWidget {
  const _Invitation(this.link);
  final Map link;

  @override
  Widget build(BuildContext context) {
    final coach = link['coach'] as Map, now = store.coach;
    return RequestCard(
      person: coach,
      title: '${coach['name']} quiere ser tu coach',
      text: now == null
          ? 'Verá tus entrenamientos y podrá ponerte rutinas.'
          : 'Si aceptas, deja de entrenarte ${now['coach']['name']}.',
      onAnswer: ({required accept}) => attempt(context, () async {
        await answerCoachLink(link['id'], accept: accept);
        await store.sync();
      }, done: accept ? '${coach['name']} ya es tu coach' : null),
    );
  }
}
