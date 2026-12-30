import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config.dart';
import '../../data/store/store.dart';
import 'skin.dart';

/// The top of a screen painted with the gym's color: the clock and the battery are read on it.
class BrandTop extends StatelessWidget {
  const BrandTop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final light = context.skin.onBrand.computeLuminance() > .5;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: light ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: context.skin.bg,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: context.skin.dark ? Brightness.light : Brightness.dark,
      ),
      child: child,
    );
  }
}

/// The gym's color. Coaches and members see the same; on a local build, the one chosen in settings.
Color brandColor() {
  final hex = '${store.gym?['color'] ?? store.value<String>('color') ?? ''}';
  final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return v == null || hex.length != 7 ? const Color(Config.brand) : Color(0xFF000000 | v);
}

ThemeMode themeMode() => switch (store.value<String>('theme')) {
  'dark' => ThemeMode.dark,
  'system' => ThemeMode.system,
  _ => ThemeMode.light,
};
