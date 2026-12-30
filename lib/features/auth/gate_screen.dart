import 'package:flutter/material.dart';

import '../../ui/brand/logo.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/navigation.dart';
import 'code_screen.dart';
import 'login_screen.dart';

/// Before signing in: a code from the gym, or an account one already has.
class GateScreen extends StatelessWidget {
  const GateScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(alignment: Alignment.centerLeft, child: Wordmark()),
            Expanded(
              child: Center(child: Mark(size: MediaQuery.sizeOf(context).width * .62)),
            ),
            Text('Tu gimnasio en tu celular', style: numStyle(34, color: context.skin.ink)),
            const SizedBox(height: 22),
            AppButton('Tengo un código', Icons.key_outlined, () {
              push(context, const CodeScreen());
            }),
            const SizedBox(height: 10),
            AppButton('Ya tengo cuenta', Icons.login, () {
              push(context, const LoginScreen());
            }, look: ButtonLook.plain),
          ],
        ),
      ),
    ),
  );
}
