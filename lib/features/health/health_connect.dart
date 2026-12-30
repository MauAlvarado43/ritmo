import 'package:flutter/material.dart';

import '../../data/live.dart';
import '../../devices/devices.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/surface_card.dart';

/// Offers to bring what the watch measures. Nothing if it already comes, or if the phone cannot.
class ConnectHealthCard extends LiveWidget {
  const ConnectHealthCard(this.text, {super.key});

  /// What would come.
  final String text;

  @override
  Widget build(BuildContext context) {
    if (!devices.healthAvailable || devices.healthGranted.isNotEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Conecta tu reloj',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
            ),
            Text(text, style: TextStyle(color: context.skin.muted)),
            const SizedBox(height: 12),
            AppButton(
              'Conectar',
              Icons.sync,
              () => attempt(context, devices.askHealth),
              small: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// The way to change what Health Connect shares, at the end of the screens that use it.
class HealthPermissions extends LiveWidget {
  const HealthPermissions({super.key});

  @override
  Widget build(BuildContext context) => devices.healthGranted.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: LinkButton(
              devices.reading ? 'Actualizando' : 'Permisos de Health Connect',
              Icons.settings_outlined,
              devices.reading ? null : devices.openHealth,
            ),
          ),
        );
}
