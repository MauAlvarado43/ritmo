import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/links.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/rows.dart';
import 'account_actions.dart';

/// What only exists with an account: what is left to send, password and one's own data.
class AccountSection extends LiveWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FutureBuilder(
          future: store.waiting,
          builder: (_, s) => DetailRow(
            'En tu cuenta',
            store.syncing
                ? 'Guardando'
                : (s.data ?? 0) == 0
                ? 'Todo guardado'
                : plural(s.data!, 'cambio por enviar', 'cambios por enviar'),
            onTap: () => attempt(context, store.sync, done: 'Todo al día'),
          ),
        ),
        DetailRow('Contraseña', 'Cambiar', onTap: () => changePassword(context)),
        DetailRow('Descargar mis datos', '', onTap: () => exportMyData(context)),
        DetailRow(
          'Aviso de privacidad',
          '',
          onTap: () => launchUrl(Uri.parse(privacyUrl), mode: LaunchMode.externalApplication),
        ),
      ],
    );
  }
}
