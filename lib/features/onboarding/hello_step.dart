import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/brand/logo.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';

class HelloStep extends LiveWidget {
  const HelloStep({super.key, required this.onDone});
  final VoidCallback onDone;

  String get _title => Config.local
      ? 'Tu entrenamiento, en tu celular'
      : 'Hola, ${'${store.user['name'] ?? ''}'.split(' ').first}';

  /// What the gym wrote, if it wrote something.
  String get _text {
    if (Config.local) return 'Rutinas, comida, medidas y sueño, sin cuenta y sin internet.';
    final own = '${store.gym?['welcome'] ?? ''}';
    return own.isEmpty ? 'Ya eres parte de ${store.gym?['name'] ?? Config.name}.' : own;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        const Align(alignment: Alignment.centerLeft, child: GymLogo(height: 72)),
        const SizedBox(height: 28),
        Text(_title, style: numStyle(40, color: context.skin.ink)),
        const SizedBox(height: 10),
        Text(_text, style: const TextStyle(fontSize: 18)),
        const Spacer(flex: 2),
        AppButton('Empezar', Icons.arrow_forward, onDone),
      ],
    ),
  );
}
