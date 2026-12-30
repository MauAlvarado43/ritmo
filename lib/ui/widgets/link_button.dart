import 'package:flutter/material.dart';

import '../theme/skin.dart';

/// A small action inside a row or next to a title.
class LinkButton extends StatelessWidget {
  const LinkButton(this.label, this.icon, this.onTap, {super.key, this.danger = false, this.color});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool danger;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = onTap == null
        ? context.skin.muted
        : color ?? (danger ? context.skin.danger : context.skin.link);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 19, color: c),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w600, color: c),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
