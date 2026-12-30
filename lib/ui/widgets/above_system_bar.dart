import 'package:flutter/material.dart';

import '../theme/skin.dart';

/// Keeps every screen, sheet and dialog above the phone's own buttons, which are drawn on the background.
/// With the keyboard open there is nothing to keep: it covers them.
class AboveSystemBar extends StatelessWidget {
  const AboveSystemBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.skin.bg,
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: MediaQuery.removePadding(context: context, removeBottom: true, child: child),
    ),
  );
}
