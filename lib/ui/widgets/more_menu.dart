import 'package:flutter/material.dart';

import '../theme/skin.dart';
import 'sheets.dart';

class MenuAction {
  const MenuAction(this.icon, this.name, this.run, {this.hint, this.danger = false});
  final IconData icon;
  final String name;
  final String? hint;
  final VoidCallback run;
  final bool danger;
}

/// Everything else one can do here, each with its name and what it does.
class MoreMenu extends StatelessWidget {
  const MoreMenu(this.acts, {super.key, this.color});
  final List<MenuAction> acts;
  final Color? color;
  @override
  Widget build(BuildContext context) => acts.isEmpty
      ? const SizedBox.shrink()
      : IconButton(
          tooltip: 'Más acciones',
          icon: Icon(Icons.more_vert, color: color ?? context.skin.muted),
          onPressed: () => showSheet(
            context,
            builder: (c) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, a) in acts.indexed) ...[
                  if (a.danger && i > 0 && !acts[i - 1].danger) const Divider(height: 13),
                  ListTile(
                    leading: Icon(a.icon, color: a.danger ? c.skin.danger : c.skin.muted),
                    title: Text(
                      a.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: a.danger ? c.skin.danger : null,
                      ),
                    ),
                    subtitle: a.hint == null ? null : Text(a.hint!),
                    onTap: () {
                      Navigator.pop(c);
                      a.run();
                    },
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
}
