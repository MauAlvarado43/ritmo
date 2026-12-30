import 'package:flutter/material.dart';

import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/avatar.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/remote_view.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/sheets.dart';

/// The coaches of the gym. One sends a request; the coach is the one who accepts.
class CoachPickerScreen extends LiveWidget {
  const CoachPickerScreen({super.key});

  Future<void> _ask(BuildContext context, Doc? coach) async {
    final text = TextEditingController();
    final sent = await showSheet<bool>(
      context,
      title: coach == null ? 'Que el gimnasio decida' : 'Pedirle a ${coach['name']}',
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if ('${coach?['bio'] ?? ''}'.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text('${coach!['bio']}', style: TextStyle(color: c.skin.muted)),
            ),
          TextField(
            controller: text,
            maxLines: 3,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'Qué buscas, tus horarios, alguna lesión (opcional)',
            ),
          ),
          const SizedBox(height: 10),
          AppButton('Enviar solicitud', Icons.send_outlined, () async {
            if (await attempt(c, () async {
                  await store.api.call(
                    'POST',
                    '/coach-links',
                    body: {'coach_id': coach?['id'], 'message': text.text},
                  );
                  await store.sync();
                }, done: 'Solicitud enviada') &&
                c.mounted) {
              Navigator.pop(c, true);
            }
          }),
        ],
      ),
    );
    if (sent == true && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pedir coach')),
    body: RemoteView(
      load: () => store.remote('/me/coaches'),
      kept: () => store.kept('/me/coaches'),
      builder: (context, data, _) {
        final List list = data;
        if (list.isEmpty) {
          return const EmptyState(Icons.sports, 'Tu gimnasio todavía no tiene coaches');
        }
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            for (final c in list)
              ListRow(
                onTap: () => _ask(context, Doc.from(c)),
                child: Row(
                  children: [
                    Avatar(c, size: 48),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${c['name']}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                          ),
                          if ('${c['bio']}'.isNotEmpty)
                            Text(
                              '${c['bio']}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: context.skin.muted),
                            ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: context.skin.muted),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            LinkButton(
              'Cualquiera, que el gimnasio decida',
              Icons.shuffle,
              () => _ask(context, null),
            ),
          ],
        );
      },
    ),
  );
}
