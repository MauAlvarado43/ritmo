import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fitness_local_first/ui/brand_mark.dart';

class AppFrame extends StatelessWidget {
  const AppFrame({
    super.key,
    required this.child,
    required this.index,
    this.title,
  });
  final Widget child;
  final int index;
  final String? title;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          const BrandMark(size: 30),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              title ?? 'RITMO',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          key: const Key('open-settings'),
          tooltip: 'Perfil y ajustes',
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.manage_accounts_outlined),
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: child,
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (i) =>
          context.go(['/', '/training', '/stats', '/settings'][i]),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Inicio'),
        NavigationDestination(
          icon: Icon(Icons.fitness_center),
          label: 'Entrenar',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          label: 'Progreso',
        ),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Tú'),
      ],
    ),
  );
}
