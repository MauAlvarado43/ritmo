import 'package:flutter/material.dart';

import '../../ui/theme/skin.dart';

class SetRow extends StatelessWidget {
  const SetRow(this.cells, {super.key, this.head = false, this.state = 0, this.onTap});
  final List<String> cells;
  final bool head;

  /// 0 to do, 1 now, 2 done.
  final int state;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final k = context.skin,
        color = head || state == 0 ? k.muted : k.ink,
        style = head
            ? TextStyle(fontSize: 14, color: color)
            : TextStyle(
                fontSize: 17,
                color: color,
                fontWeight: state == 1 ? FontWeight.w600 : FontWeight.w400,
                fontFeatures: const [FontFeature.tabularFigures()],
              );
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        constraints: BoxConstraints(minHeight: head ? 28 : 46),
        decoration: BoxDecoration(
          color: state == 2 ? k.accent.withValues(alpha: .09) : null,
          border: Border(
            bottom: BorderSide(color: k.line),
            left: BorderSide(color: state == 1 ? k.accent : Colors.transparent, width: 3),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            SizedBox(width: 44, child: Text(cells[0], style: style)),
            Expanded(
              flex: 3,
              child: Text(
                cells[1],
                textAlign: TextAlign.center,
                style: head ? style : style.copyWith(color: k.muted, fontWeight: FontWeight.w400),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(cells[2], textAlign: TextAlign.center, style: style),
            ),
            Expanded(
              flex: 2,
              child: Text(cells[3], textAlign: TextAlign.center, style: style),
            ),
            SizedBox(
              width: 24,
              child: state == 2 ? Icon(Icons.check, size: 20, color: k.accent) : null,
            ),
          ],
        ),
      ),
    );
  }
}
