import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_local_first/ui/palette.dart';

class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });
  final String title, subtitle, route;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: primary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: const TextStyle(color: muted)),
      trailing: const Icon(Icons.chevron_right, color: muted),
      onTap: () => context.push(route),
    ),
  );
}
