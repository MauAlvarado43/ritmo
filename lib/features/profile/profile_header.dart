import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/avatar.dart';
import '../../ui/widgets/feedback.dart';

/// Photo, name and the few facts about oneself.
class ProfileHeader extends LiveWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final k = context.skin, u = store.user;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Semantics(
              button: true,
              label: 'Cambiar foto',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: Config.local
                    ? null
                    : () async {
                        final f = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 1200,
                        );
                        if (f != null && context.mounted) {
                          await attempt(context, () async {
                            await store.api.upload('/me/photo', File(f.path));
                            await store.sync();
                          }, done: 'Foto actualizada');
                        }
                      },
                child: Avatar(u, size: 68, color: k.brand, on: k.onBrand),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${u['name'] ?? 'Sin nombre'}', style: numStyle(26, color: k.ink)),
                  Text(
                    [
                      if (store.latest('weight_kg') != null)
                        '${trim(store.latest('weight_kg'))} kg',
                      if (u['height_cm'] != null) '${trim(u['height_cm'])} cm',
                      if ('${u['goal'] ?? ''}'.isNotEmpty) '${u['goal']}',
                    ].join(' · '),
                    style: TextStyle(color: k.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
