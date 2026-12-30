import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/skin.dart';

// ---------------------------------------------------------------- buttons

enum ButtonLook { main, plain, danger, dangerFill }

class AppButton extends StatefulWidget {
  const AppButton(
    this.label,
    this.icon,
    this.onTap, {
    super.key,
    this.look = ButtonLook.main,
    this.wide = true,
    this.small = false,
    this.onDark,
  });
  final String label;
  final IconData icon;
  final FutureOr<void> Function()? onTap;
  final ButtonLook look;
  final bool wide, small;

  /// On top of the gym's color: the colors go the other way around.
  final Color? onDark;
  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool busy = false;
  Future<void> _tap() async {
    final r = widget.onTap!();
    if (r is! Future) return;
    setState(() => busy = true);
    try {
      await r;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.skin, on = widget.onTap != null;
    final (bg, fg, side) = switch (widget.look) {
      ButtonLook.main =>
        widget.onDark != null
            ? (s.onBrand, s.brand, null)
            : (s.brand, s.onBrand, Skin.contrast(s.brand, s.bg) < 1.35 ? s.bar : null),
      ButtonLook.plain => (Colors.transparent, widget.onDark ?? s.ink, widget.onDark ?? s.bar),
      ButtonLook.danger => (Colors.transparent, s.danger, s.danger),
      ButtonLook.dangerFill => (s.dangerFill, Colors.white, null),
    };
    final child = Row(
      mainAxisSize: widget.wide ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        else
          Icon(widget.icon, size: 21, color: on ? fg : s.muted),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: widget.small ? 16 : 17,
              fontWeight: FontWeight.w600,
              color: on ? fg : s.muted,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: on,
      child: Material(
        color: on ? bg : s.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: side == null || !on ? BorderSide.none : BorderSide(color: side),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: on && !busy ? _tap : null,
          child: Container(
            constraints: BoxConstraints(minHeight: widget.small ? 44 : 52),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: child,
          ),
        ),
      ),
    );
  }
}
