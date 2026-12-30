import 'package:flutter/material.dart';

import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/section_title.dart';
import 'sharing_row.dart';

/// What the coach and the gym may see, each apart.
class SharingSection extends LiveWidget {
  const SharingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final k = context.skin, share = Doc.from(store.me['sharing'] ?? {'coach': [], 'gym': []});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Quién ve mis datos'),
        Row(
          children: [
            const Expanded(child: SizedBox()),
            SizedBox(
              width: 70,
              child: Text(
                'Coach',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: k.muted),
              ),
            ),
            SizedBox(
              width: 78,
              child: Text(
                'Gimnasio',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: k.muted),
              ),
            ),
          ],
        ),
        const SharingRow('Entrenamientos', {}, null),
        for (final (key, n) in const [
          ('body', 'Peso y medidas'),
          ('food', 'Comidas'),
          ('sleep', 'Sueño'),
        ])
          SharingRow(
            n,
            {
              for (final a in ['coach', 'gym']) a: (share[a] as List).contains(key),
            },
            (a) {
              final l = [...share[a] as List];
              l.contains(key) ? l.remove(key) : l.add(key);
              store.saveSharing({...share, a: l});
            },
          ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('Tus fotos de progreso son solo tuyas.', style: TextStyle(color: k.muted)),
        ),
      ],
    );
  }
}
