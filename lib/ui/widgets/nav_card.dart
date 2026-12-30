import 'package:flutter/material.dart';

import '../theme/skin.dart';
import 'surface_card.dart';

/// A card that leads somewhere: an icon, what it is and a line about it.
class NavCard extends StatelessWidget {
  const NavCard(this.icon, this.title, this.text, {super.key, required this.onTap});
  final IconData icon;
  final String title, text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(icon, size: 28, color: context.skin.link),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17)),
              Text(text, style: TextStyle(color: context.skin.muted)),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: context.skin.muted),
      ],
    ),
  );
}
