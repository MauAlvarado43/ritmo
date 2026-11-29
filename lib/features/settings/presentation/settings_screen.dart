import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/features/settings/application/providers.dart';
import 'package:fitness_local_first/features/settings/presentation/widgets/settings_form.dart';
import 'package:fitness_local_first/ui/app_frame.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppFrame(
    index: 3,
    title: 'Perfil y ajustes',
    child: ref
        .watch(personalSettingsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: OutlinedButton(
              onPressed: () => ref.invalidate(personalSettingsProvider),
              child: const Text('Reintentar'),
            ),
          ),
          data: (settings) => SettingsForm(
            settings: settings,
            onSave: ref.read(settingsRepositoryProvider).save,
          ),
        ),
  );
}
