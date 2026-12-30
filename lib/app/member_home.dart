import 'package:flutter/material.dart';

import '../core/asked_tab.dart';
import '../features/body/body_tab.dart';
import '../features/food/food_tab.dart';
import '../features/progress/progress_tab.dart';
import '../features/today/today_tab.dart';
import '../features/training/train_tab.dart';
import '../ui/widgets/bottom_tabs.dart';

class MemberHome extends StatefulWidget {
  const MemberHome({super.key});
  @override
  State<MemberHome> createState() => _MemberHomeState();
}

class _MemberHomeState extends State<MemberHome> {
  int tab = 0;
  void go(int i) => setState(() => tab = i);
  void _asked() {
    if (askedTab.value == null || !mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
    go(askedTab.value!);
    askedTab.value = null;
  }

  @override
  void initState() {
    super.initState();
    tab = askedTab.value ?? 0;
    askedTab
      ..value = null
      ..addListener(_asked);
  }

  @override
  void dispose() {
    askedTab.removeListener(_asked);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: tab == 0,
    onPopInvokedWithResult: (done, _) {
      if (!done) go(0);
    },
    child: Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          for (final (i, t) in const [
            TodayTab(),
            TrainTab(),
            BodyTab(),
            FoodTab(),
            ProgressTab(),
          ].indexed)
            _LazyTab(on: tab == i, child: t),
        ],
      ),
      bottomNavigationBar: BottomTabs(tab, go, const [
        (Icons.home_outlined, Icons.home, 'Hoy'),
        (Icons.fitness_center_outlined, Icons.fitness_center, 'Entrenar'),
        (Icons.accessibility_new_outlined, Icons.accessibility_new, 'Cuerpo'),
        (Icons.restaurant_outlined, Icons.restaurant, 'Comida'),
        (Icons.show_chart, Icons.show_chart, 'Progreso'),
      ]),
    ),
  );
}

/// Builds a tab the first time it is opened, and animates it when it comes into view.
class _LazyTab extends StatefulWidget {
  const _LazyTab({required this.on, required this.child});
  final bool on;
  final Widget child;
  @override
  State<_LazyTab> createState() => _LazyTabState();
}

class _LazyTabState extends State<_LazyTab> {
  bool seen = false;
  @override
  Widget build(BuildContext context) {
    seen |= widget.on;
    return !seen
        ? const SizedBox.shrink()
        : TickerMode(
            enabled: widget.on,
            child: AnimatedOpacity(
              opacity: widget.on ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: widget.child,
            ),
          );
  }
}
