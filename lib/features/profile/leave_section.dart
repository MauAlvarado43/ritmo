import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/sheets.dart';
import 'account_actions.dart';

/// Signing out, leaving the gym and deleting the account.
class LeaveSection extends LiveWidget {
  const LeaveSection({super.key});

  @override
  Widget build(BuildContext context) {
    final gym = store.gym;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        AppButton('Cerrar sesión', Icons.logout, () async {
          final n = await store.waiting;
          if (!context.mounted ||
              n > 0 &&
                  !await confirm(
                    context,
                    title: '¿Cerrar sesión?',
                    text:
                        'Hay ${plural(n, 'cambio', 'cambios')} sin enviar. Si no hay internet, se ${n == 1 ? 'pierde' : 'pierden'}.',
                    action: 'Cerrar sesión',
                    icon: Icons.logout,
                  )) {
            return;
          }
          if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
          await store.signOut();
        }, look: ButtonLook.plain),
        const SizedBox(height: 10),
        if (gym != null && !store.asCoach)
          AppButton(
            'Salir del gimnasio',
            Icons.exit_to_app,
            () => leaveGym(context),
            look: ButtonLook.danger,
          ),
        const SizedBox(height: 10),
        AppButton(
          'Eliminar mi cuenta',
          Icons.delete_outline,
          () => deleteAccount(context),
          look: ButtonLook.danger,
        ),
      ],
    );
  }
}
