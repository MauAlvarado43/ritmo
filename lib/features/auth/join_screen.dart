import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/links.dart';
import '../../data/api_error.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/brand/logo.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/check_row.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/surface_card.dart';
import 'form_errors.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key, required this.code, required this.invite});
  final String code;
  final Doc invite;
  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> with FormErrors {
  late final name = TextEditingController(text: widget.invite['name']),
      email = TextEditingController(text: widget.invite['email']),
      password = TextEditingController();
  late bool known = widget.invite['has_account'] == true;
  bool accept = false;
  bool get reset => widget.invite['kind'] == 'reset';

  Future<void> _join() => go(() async {
    if (reset) return store.signIn('/auth/reset', {'code': widget.code, 'password': password.text});
    try {
      await store.signIn('/auth/join', {
        'code': widget.code,
        'email': email.text.trim(),
        'password': password.text,
        'name': known ? '' : name.text.trim(),
        'accept_privacy': accept,
      });
      await store.set('welcome', true);
    } on ApiError catch (e) {
      if (e.status == 409) setState(() => known = true);
      rethrow;
    }
  });

  @override
  Widget build(BuildContext context) {
    final i = widget.invite,
        gym = i['gym'] as Map?,
        color = Color(
          0xFF000000 |
              (int.tryParse('${gym?['color'] ?? '#1F5FBF'}'.substring(1), radix: 16) ?? 0x1F5FBF),
        );
    // The gym's color from the first screen.
    return Theme(
      data: Skin.of(color, dark: context.skin.dark).theme,
      child: Builder(
        builder: (context) => Screen(
          title: reset
              ? 'Elige tu nueva contraseña'
              : known
              ? 'Únete con tu cuenta'
              : 'Crea tu cuenta',
          children: [
            if (gym != null && !reset)
              SurfaceCard(
                child: Row(
                  children: [
                    GymLogo(gym: gym, height: 42),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${gym['name']}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                          ),
                          if (i['coach'] != null)
                            Text(
                              'Con ${i['coach']['name']}',
                              style: TextStyle(color: context.skin.muted),
                            )
                          else if (i['role'] != 'member')
                            Text(
                              i['role'] == 'coach' ? 'Entras como coach' : 'Vas a administrar',
                              style: TextStyle(color: context.skin.muted),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            if (!reset && !known)
              LabeledField(
                'Nombre',
                child: TextField(
                  key: const Key('name'),
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                ),
              ),
            if (!reset)
              LabeledField(
                'Correo',
                child: TextField(
                  key: const Key('email'),
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                ),
              ),
            LabeledField(
              known && !reset ? 'Tu contraseña' : 'Contraseña',
              hint: known && !reset ? null : '8 caracteres o más',
              child: TextField(
                key: const Key('password'),
                controller: password,
                obscureText: true,
                autofillHints: [
                  known && !reset ? AutofillHints.password : AutofillHints.newPassword,
                ],
              ),
            ),
            if (!reset && !known)
              CheckRow(
                on: accept,
                label: 'Acepto el aviso de privacidad',
                hint: 'Incluye datos de salud como peso, comida y sueño. Tú decides quién los ve.',
                onChanged: (v) => setState(() => accept = v),
                trailing: IconButton(
                  tooltip: 'Leer el aviso',
                  icon: Icon(Icons.open_in_new, color: context.skin.link),
                  onPressed: () =>
                      launchUrl(Uri.parse(privacyUrl), mode: LaunchMode.externalApplication),
                ),
              ),
            const SizedBox(height: 16),
            problem,
            AppButton(
              reset
                  ? 'Guardar y entrar'
                  : known
                  ? 'Unirme'
                  : 'Crear cuenta',
              reset ? Icons.key_outlined : Icons.person_add_alt,
              reset || known || accept ? _join : null,
            ),
          ],
        ),
      ),
    );
  }
}
