import 'package:flutter/material.dart';

import '../theme/skin.dart';

class BottomTabs extends StatelessWidget {
  const BottomTabs(this.on, this.go, this.items, {super.key, this.badges = const {}});
  final int on;
  final ValueChanged<int> go;
  final List<(IconData, IconData, String)> items;
  final Map<int, int> badges;
  @override
  Widget build(BuildContext context) {
    final s = context.skin;
    return Container(
      decoration: BoxDecoration(
        color: s.bg,
        border: Border(top: BorderSide(color: s.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (final (i, t) in items.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: on == i,
                    label: t.$3,
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => go(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Badge(
                            isLabelVisible: (badges[i] ?? 0) > 0,
                            label: Text('${badges[i] ?? 0}'),
                            backgroundColor: s.brand,
                            textColor: s.onBrand,
                            child: AnimatedScale(
                              scale: on == i ? 1.08 : 1,
                              duration: const Duration(milliseconds: 160),
                              child: Icon(on == i ? t.$2 : t.$1, color: on == i ? s.link : s.muted),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.$3,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: on == i ? FontWeight.w600 : FontWeight.w400,
                              color: on == i ? s.link : s.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
