import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/num_style.dart';
import '../theme/skin.dart';

/// A screen that opens on top of another: back, title and its actions.
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    this.title,
    required this.children,
    this.actions = const [],
    this.bottom,
    this.onRefresh,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 28),
  });

  /// None when what comes first already says where one is.
  final String? title;
  final List<Widget> children, actions;
  final Widget? bottom;
  final Future<void> Function()? onRefresh;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final list = ListView(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (title != null) ...[
          Semantics(
            header: true,
            child: Text(title!, style: numStyle(32, color: context.skin.ink)),
          ),
          const SizedBox(height: 14),
        ],
        ...children,
      ],
    );
    return Scaffold(
      appBar: AppBar(
        leading: Navigator.canPop(context)
            ? IconButton(
                tooltip: 'Volver',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.maybePop(context),
              )
            : null,
        actions: [...actions, const SizedBox(width: 10)],
      ),
      body: onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list),
      bottomNavigationBar: bottom == null ? null : BottomBar(child: bottom!),
    );
  }
}

class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.skin.bg,
      border: Border(top: BorderSide(color: context.skin.line)),
    ),
    padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(top: false, child: child),
  );
}
