import 'package:flutter/material.dart';

import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/avatar.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/sheets.dart';
import '../coaching/coach_picker.dart';

/// Who trains me, and the ways to change it.
void showMyCoach(BuildContext context, Doc link) => showSheet<void>(
  context,
  builder: (c) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Avatar(link['coach'], size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Text('${link['coach']['name']}', style: numStyle(26, color: c.skin.ink)),
            ),
          ],
        ),
        if ('${link['bio'] ?? ''}'.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 12), child: Text('${link['bio']}')),
        const SizedBox(height: 18),
        AppButton('Cambiar de coach', Icons.swap_horiz, () {
          Navigator.pop(c);
          push(context, const CoachPickerScreen());
        }, look: ButtonLook.plain),
        const SizedBox(height: 10),
        AppButton('Entrenar por mi cuenta', Icons.person_outline, () async {
          Navigator.pop(c);
          if (await confirm(
                context,
                title: '¿Dejar a ${link['coach']['name']}?',
                text: 'Te quedas con tus rutinas y ya no verá tus datos.',
                action: 'Entrenar por mi cuenta',
                icon: Icons.person_outline,
              ) &&
              context.mounted) {
            await attempt(context, () async {
              await store.api.call('POST', '/me/leave-coach');
              await store.sync();
            });
          }
        }, look: ButtonLook.danger),
      ],
    ),
  ),
);
