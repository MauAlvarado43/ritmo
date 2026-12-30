import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../devices/devices.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/sheets.dart';

/// How the watch works and whether it is near.
void showWatchHelp(BuildContext context) => showSheet<void>(
  context,
  title: 'Tu reloj',
  builder: (c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Con ${Config.name} en tu reloj con Wear OS puedes entrenar sin el celular. Tus rutinas llegan solas y tus series regresan cuando los dos están cerca.',
      ),
      const SizedBox(height: 12),
      Text(
        '${devices.watchNearby == true ? 'Tu reloj está cerca y al día.' : 'No encontramos un reloj cerca con la app.'}${store.value('watch_at') == null ? '' : ' Último entrenamiento recibido: ${ago(at(store.value('watch_at'))).toLowerCase()}.'}',
        style: TextStyle(color: c.skin.muted),
      ),
      const SizedBox(height: 16),
      AppButton('Buscar otra vez', Icons.sync, () async {
        await devices.refresh();
        if (c.mounted) Navigator.pop(c);
      }),
    ],
  ),
);
