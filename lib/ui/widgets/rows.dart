import 'package:flutter/material.dart';

import '../theme/skin.dart';

class ListRow extends StatelessWidget {
  const ListRow({super.key, required this.child, this.onTap, this.last = false, this.pad = 10});
  final Widget child;
  final VoidCallback? onTap;
  final bool last;
  final double pad;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: EdgeInsets.symmetric(vertical: pad),
      alignment: Alignment.centerLeft,
      decoration: last
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: context.skin.line)),
            ),
      child: child,
    ),
  );
}

class DetailRow extends StatelessWidget {
  const DetailRow(this.name, this.value, {super.key, this.onTap, this.danger = false, this.child});
  final String name, value;
  final VoidCallback? onTap;
  final bool danger;
  final Widget? child;
  @override
  Widget build(BuildContext context) => ListRow(
    onTap: onTap,
    child: Row(
      children: [
        Text(name),
        const SizedBox(width: 16),
        Expanded(
          child: child == null
              ? Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: danger ? context.skin.danger : context.skin.muted,
                    fontWeight: danger ? FontWeight.w600 : null,
                  ),
                )
              : Align(alignment: Alignment.centerRight, child: child),
        ),
        if (onTap != null) Icon(Icons.chevron_right, color: context.skin.muted),
      ],
    ),
  );
}
