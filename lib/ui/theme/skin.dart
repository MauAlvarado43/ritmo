import 'dart:math';

import 'package:flutter/material.dart';

/// The colors of the screen. A gym picks one and the rest is derived so that everything reads (docs/DISENO.md).
class Skin extends ThemeExtension<Skin> {
  const Skin({
    required this.dark,
    required this.bg,
    required this.surface,
    required this.line,
    required this.ink,
    required this.muted,
    required this.bar,
    required this.danger,
    required this.dangerFill,
    required this.good,
    required this.skin,
    required this.brand,
    required this.onBrand,
    required this.link,
    required this.accent,
  });
  final bool dark;
  final Color bg,
      surface,
      line,
      ink,
      muted,
      bar,
      danger,
      dangerFill,
      good,
      skin,
      brand,
      onBrand,
      link,
      accent;

  factory Skin.of(Color brand, {required bool dark}) {
    final bg = dark ? const Color(0xFF1A1B1D) : const Color(0xFFFFFFFF);
    const white = Color(0xFFFFFFFF), ink = Color(0xFF15171A);
    return Skin(
      dark: dark,
      bg: bg,
      surface: dark ? const Color(0xFF26282B) : const Color(0xFFF3F4F5),
      line: dark ? const Color(0xFF3A3D41) : const Color(0xFFDCDEE1),
      ink: dark ? const Color(0xFFF1F1EF) : ink,
      muted: dark ? const Color(0xFFA3A7AC) : const Color(0xFF5D6167),
      bar: dark ? const Color(0xFF7F858C) : const Color(0xFF84898F),
      danger: dark ? const Color(0xFFFF8A88) : const Color(0xFFB71C26),
      dangerFill: dark ? const Color(0xFFC4353D) : const Color(0xFFB71C26),
      good: dark ? const Color(0xFF6CCB93) : const Color(0xFF1F6F43),
      skin: dark ? const Color(0xFF474B51) : const Color(0xFFD3D7DB),
      brand: brand,
      onBrand: contrast(white, brand) >= 4.5
          ? white
          : contrast(ink, brand) >= 4.5
          ? ink
          : const Color(0xFF000000),
      link: readable(brand, bg, 4.8),
      accent: readable(brand, bg, 3),
    );
  }

  static double contrast(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return (max(x, y) + .05) / (min(x, y) + .05);
  }

  /// Darkens or lightens a color, as little as possible, until it reads on the background.
  static Color readable(Color c, Color on, double least) {
    final to = on.computeLuminance() > .4 ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    for (var k = 0.0; k <= 1; k += .03) {
      final v = Color.lerp(c, to, k)!;
      if (contrast(v, on) >= least) return v;
    }
    return to;
  }

  /// Behind videos and drawings: always light, because they are drawn for it.
  static const video = Color(0xFFEAEBE6);
  Color mix(double k) => Color.lerp(skin, accent, k)!;

  @override
  Skin copyWith() => this;
  @override
  Skin lerp(Skin? other, double t) => t < .5 || other == null ? this : other;

  ThemeData get theme {
    TextStyle t(double size, FontWeight w, [Color? c]) => TextStyle(
      fontFamily: 'Barlow',
      fontSize: size,
      fontWeight: w,
      color: c ?? ink,
      height: 1.35,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      fontFamily: 'Barlow',
    );
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: c, width: w),
    );
    return base.copyWith(
      extensions: [this],
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      splashFactory: InkSparkle.splashFactory,
      dividerColor: line,
      colorScheme: base.colorScheme.copyWith(
        primary: brand,
        onPrimary: onBrand,
        secondary: accent,
        surface: bg,
        onSurface: ink,
        error: danger,
        outline: bar,
        surfaceContainerHighest: surface,
      ),
      textTheme: base.textTheme.copyWith(
        bodyMedium: t(16, FontWeight.w400),
        bodyLarge: t(16, FontWeight.w400),
        bodySmall: t(14, FontWeight.w400, muted),
        titleMedium: t(16, FontWeight.w600),
        titleLarge: t(20, FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: t(18, FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        border: border(bar),
        enabledBorder: border(bar),
        focusedBorder: border(link, 2),
        errorBorder: border(danger),
        focusedErrorBorder: border(danger, 2),
        hintStyle: t(16, FontWeight.w400, muted),
        errorStyle: t(14, FontWeight.w400, danger),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: link,
        selectionColor: accent.withValues(alpha: .3),
        selectionHandleColor: link,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: t(16, FontWeight.w500, bg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: _SlideTransitionsBuilder()},
      ),
    );
  }
}

/// Goes in from the right and back the same way.
class _SlideTransitionsBuilder extends PageTransitionsBuilder {
  const _SlideTransitionsBuilder();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> a,
    Animation<double> b,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final c = CurvedAnimation(
      parent: a,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: c,
      child: SlideTransition(
        position: Tween(begin: const Offset(.12, 0), end: Offset.zero).animate(c),
        child: child,
      ),
    );
  }
}

extension SkinContext on BuildContext {
  Skin get skin => Theme.of(this).extension<Skin>()!;
}
