import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/screen.dart';
import 'join_screen.dart';

class CodeScreen extends StatefulWidget {
  const CodeScreen({super.key, this.reset = false});
  final bool reset;
  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  final code = TextEditingController();
  String? error;
  Future<void> _next() async {
    setState(() => error = null);
    final c = code.text.trim().toUpperCase();
    if (c.isEmpty) return;
    try {
      final i = Doc.from(await store.api.peek('/auth/invitation/${Uri.encodeComponent(c)}'));
      if (mounted) await push(context, JoinScreen(code: c, invite: i));
    } catch (e) {
      if (mounted) setState(() => error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: widget.reset ? 'Recupera tu cuenta' : 'Escribe tu código',
    children: [
      Text(
        widget.reset
            ? 'Pide un código en recepción. Sirve durante dos días.'
            : 'Te lo dio tu gimnasio. Se ve así: HN-7KQ2MX',
        style: TextStyle(color: context.skin.muted),
      ),
      const SizedBox(height: 18),
      TextField(
        key: const Key('code'),
        controller: code,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        autocorrect: false,
        style: numStyle(34, color: context.skin.ink),
        textAlign: TextAlign.center,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9-]')),
          LengthLimitingTextInputFormatter(12),
        ],
        onSubmitted: (_) => _next(),
        decoration: InputDecoration(errorText: error, errorMaxLines: 3),
      ),
      const SizedBox(height: 16),
      AppButton('Continuar', Icons.arrow_forward, _next),
    ],
  );
}
