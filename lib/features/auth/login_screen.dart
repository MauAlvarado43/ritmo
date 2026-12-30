import 'package:flutter/material.dart';

import '../../data/store/store.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/screen.dart';
import 'code_screen.dart';
import 'form_errors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with FormErrors {
  final email = TextEditingController(), password = TextEditingController();
  Future<void> _enter() => go(
    () => store.signIn('/auth/login', {'email': email.text.trim(), 'password': password.text}),
  );
  @override
  Widget build(BuildContext context) => Screen(
    title: 'Entrar',
    children: [
      AutofillGroup(
        child: Column(
          children: [
            LabeledField(
              'Correo',
              child: TextField(
                key: const Key('email'),
                controller: email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.username],
                textInputAction: TextInputAction.next,
                autocorrect: false,
              ),
            ),
            LabeledField(
              'Contraseña',
              child: TextField(
                key: const Key('password'),
                controller: password,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _enter(),
              ),
            ),
          ],
        ),
      ),
      problem,
      AppButton('Entrar', Icons.login, _enter),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: LinkButton(
          'Olvidé mi contraseña',
          Icons.help_outline,
          () => push(context, const CodeScreen(reset: true)),
        ),
      ),
    ],
  );
}
