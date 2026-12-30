import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/clips.dart';
import '../../core/config.dart';
import '../../ui/brand/logo.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/sheets.dart';

/// Version and credits.
Future<void> showAbout(BuildContext context) async {
  final v = await PackageInfo.fromPlatform();
  if (!context.mounted) return;
  await showSheet<void>(
    context,
    builder: (c) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wordmark(),
          const SizedBox(height: 6),
          Text('Versión ${v.version}', style: TextStyle(color: c.skin.muted)),
          const SizedBox(height: 16),
          Text(
            'Nombres y descripciones de ejercicios: MoveKit (CC BY 4.0). '
            '${clips.isEmpty ? 'Dibujos: workout-guide de Bryl Lim (CC BY-SA 4.0), adaptados.' : 'Animaciones: free-exercise-3d (CC0).'} '
            'Mapa muscular: react-native-body-highlighter (MIT).',
          ),
          const SizedBox(height: 12),
          LinkButton(
            'Licencias',
            Icons.description_outlined,
            () => showLicensePage(
              context: c,
              applicationName: Config.name,
              applicationVersion: v.version,
            ),
          ),
        ],
      ),
    ),
  );
}
