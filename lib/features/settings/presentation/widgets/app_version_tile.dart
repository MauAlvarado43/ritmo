import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/features/settings/application/providers.dart';
import 'package:fitness_local_first/ui/design.dart';

class AppVersionTile extends ConsumerWidget {
  const AppVersionTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: ListTile(
      key: const Key('app-version'),
      leading: const Icon(Icons.info_outline, color: primary),
      title: const Text('Acerca de Ritmo'),
      subtitle: ref
          .watch(appInfoProvider)
          .when(
            loading: () => const Text('Leyendo versión…'),
            error: (_, _) => const Text('Versión no disponible'),
            data: (info) => Text(
              'Versión ${info.version} · compilación ${info.buildNumber}',
            ),
          ),
    ),
  );
}
