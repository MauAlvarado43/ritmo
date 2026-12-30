import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/sheets.dart';

Future<void> changePassword(BuildContext context) async {
  final a = TextEditingController(), b = TextEditingController();
  await showSheet<void>(
    context,
    title: 'Cambiar contraseña',
    builder: (c) => Column(
      children: [
        LabeledField('Contraseña actual', child: TextField(controller: a, obscureText: true)),
        LabeledField(
          'Contraseña nueva',
          hint: '8 caracteres o más',
          child: TextField(controller: b, obscureText: true),
        ),
        AppButton('Guardar contraseña', Icons.key_outlined, () async {
          if (await attempt(
                c,
                () => store.api.call(
                  'PUT',
                  '/auth/password',
                  body: {'current': a.text, 'password': b.text},
                ),
                done: 'Contraseña actualizada',
              ) &&
              c.mounted) {
            Navigator.pop(c);
          }
        }),
      ],
    ),
  );
}

/// Everything one has here, in a file.
Future<void> exportMyData(BuildContext context) => attempt(context, () async {
  final f = File(p.join((await getTemporaryDirectory()).path, 'magnesia-${iso(today)}.json'));
  await f.writeAsString(
    const JsonEncoder.withIndent('  ').convert(await store.api.get('/me/export')),
  );
  await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'application/json')]));
});

/// For someone who already has an account and changes gyms.
Future<void> joinGym(BuildContext context) async {
  final code = TextEditingController();
  await showSheet<void>(
    context,
    title: 'Únete a un gimnasio',
    builder: (c) => Column(
      children: [
        TextField(
          controller: code,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          style: numStyle(30, color: c.skin.ink),
        ),
        const SizedBox(height: 14),
        AppButton('Unirme', Icons.key_outlined, () async {
          if (await attempt(c, () async {
                await store.api.call('POST', '/auth/join-here', body: {'code': code.text.trim()});
                await store.sync();
              }, done: 'Ya eres parte') &&
              c.mounted) {
            Navigator.pop(c);
          }
        }),
      ],
    ),
  );
}

Future<void> leaveGym(BuildContext context) async {
  if (await confirm(
        context,
        title: '¿Salir de ${store.gym!['name']}?',
        text: 'Conservas tu cuenta y tu historial. No podrás registrar nada nuevo hasta unirte a otro gimnasio.',
        action: 'Salir del gimnasio',
        icon: Icons.exit_to_app,
      ) &&
      context.mounted) {
    await attempt(context, () async {
      await store.sync();
      await store.api.call('POST', '/me/leave-gym');
      await store.sync();
    });
  }
}

Future<void> deleteAccount(BuildContext context) async {
  final pass = TextEditingController();
  await showSheet<void>(
    context,
    title: '¿Eliminar tu cuenta?',
    builder: (c) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Se borran tus entrenamientos, medidas, comidas, videos y fotos. No se puede deshacer.',
          style: TextStyle(color: c.skin.muted),
        ),
        const SizedBox(height: 16),
        LabeledField(
          'Escribe tu contraseña',
          child: TextField(controller: pass, obscureText: true),
        ),
        AppButton('Eliminar mi cuenta', Icons.delete_outline, () async {
          if (await attempt(
                c,
                () => store.api.call('POST', '/me/delete', body: {'password': pass.text}),
              ) &&
              c.mounted) {
            Navigator.of(c).popUntil((r) => r.isFirst);
            await store.api.forget();
            await store.signOut();
          }
        }, look: ButtonLook.dangerFill),
      ],
    ),
  );
}
