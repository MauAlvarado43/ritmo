import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/brand/logo.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../coaching/coach_picker.dart';
import 'my_coach_sheet.dart';

/// The gym one belongs to: membership, coach and how to reach it.
class GymSection extends LiveWidget {
  const GymSection({super.key});

  @override
  Widget build(BuildContext context) {
    final k = context.skin, gym = store.gym!, coach = store.coach;
    final m = store.me['membership'] as Map?;
    final late = m?['expires_on'] != null && parseDay(m!['expires_on']).isBefore(today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Row(
          children: [
            const GymLogo(height: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Text('${gym['name']}', style: numStyle(21, color: k.ink)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (m?['expires_on'] != null)
          DetailRow(
            'Mensualidad',
            '${late ? 'Venció el' : 'Hasta el'} ${longDate(parseDay(m!['expires_on']))}',
            danger: late,
          ),
        if (!store.asCoach)
          DetailRow(
            'Coach',
            coach == null ? 'Entrenas por tu cuenta' : '${coach['coach']['name']}',
            onTap: coach == null ? null : () => showMyCoach(context, coach),
            child: coach == null
                ? LinkButton(
                    'Pedir coach',
                    Icons.sports,
                    () => push(context, const CoachPickerScreen()),
                  )
                : null,
          ),
        for (final (n, key) in const [('Horario', 'hours'), ('Dirección', 'address')])
          if ('${gym[key] ?? ''}'.isNotEmpty) DetailRow(n, '${gym[key]}'),
        if ('${gym['whatsapp'] ?? ''}'.isNotEmpty)
          DetailRow(
            'WhatsApp',
            '${gym['whatsapp']}',
            onTap: () {
              final d = '${gym['whatsapp']}'.replaceAll(RegExp(r'\D'), '');
              launchUrl(
                Uri.parse('https://wa.me/${d.length == 10 ? '52$d' : d}'),
                mode: LaunchMode.externalApplication,
              );
            },
          ),
      ],
    );
  }
}
