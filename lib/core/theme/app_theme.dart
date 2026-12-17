// RQ-NFR-002 / RQ-NFR-006 / DEC-NFR-012..DEC-NFR-015 / DEC-DOS-004
// "Sérénité" visual identity: sand ground, sage accent, bundled Manrope,
// soft rounded components, light and dark themes.
// Generated with Claude Code

import 'package:flutter/material.dart';

/// Palette of the "Sérénité" identity -- RQ-NFR-006 / DEC-DOS-004.
///
/// Contrast ratios (WCAG) checked in `test/core/theme/app_theme_test.dart`.
abstract final class AppPalette {
  AppPalette._();

  static const Color sand = Color(0xFFF3EFE8);
  static const Color sage = Color(0xFF3E6B57);
  static const Color ink = Color(0xFF26302B);
  static const Color inkMuted = Color(0xFF5F6B64);
  static const Color card = Color(0xFFFFFFFF);
  static const Color outline = Color(0xFFE3DDD2);
  static const Color warmContainer = Color(0xFFFBEBDD);
  static const Color onWarmContainer = Color(0xFF6B3A16);

  static const Color nightGround = Color(0xFF151A17);
  static const Color nightCard = Color(0xFF1E2520);
  static const Color nightSage = Color(0xFF8FC2A8);
  static const Color nightInk = Color(0xFFE7ECE9);
  static const Color nightInkMuted = Color(0xFFAEB8B2);
  static const Color nightOutline = Color(0xFF2F3833);
  static const Color nightWarmContainer = Color(0xFF3A2A1E);
  static const Color nightOnWarmContainer = Color(0xFFF6D3B6);
}

/// Shape and typography tokens -- DEC-DOS-004.
/// RQ-NFR-002 / RQ-NFR-006
abstract final class AppShape {
  AppShape._();

  static const String fontFamily = 'Manrope';
  static const double cardRadius = 20;
  static const double controlRadius = 16;
  static const double softShadowBlur = 12;
  static const double softShadowOffset = 2;
  static const int softShadowAlpha = 18;
}

/// Warm "attention" colours not covered by ColorScheme (alerts, next action).
/// RQ-NFR-002 / RQ-NFR-006
@immutable
class WarmColors extends ThemeExtension<WarmColors> {
  const WarmColors({required this.container, required this.onContainer});

  final Color container;
  final Color onContainer;

  // RQ-NFR-002 / RQ-NFR-006
  @override
  WarmColors copyWith({Color? container, Color? onContainer}) => WarmColors(
    container: container ?? this.container,
    onContainer: onContainer ?? this.onContainer,
  );

  // RQ-NFR-002 / RQ-NFR-006
  @override
  WarmColors lerp(WarmColors? other, double t) => other == null
      ? this
      : WarmColors(
          container: Color.lerp(container, other.container, t)!,
          onContainer: Color.lerp(onContainer, other.onContainer, t)!,
        );
}

/// Light theme -- RQ-NFR-006.
ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppPalette.sage).copyWith(
    primary: AppPalette.sage,
    onPrimary: AppPalette.card,
    surface: AppPalette.sand,
    onSurface: AppPalette.ink,
    onSurfaceVariant: AppPalette.inkMuted,
    surfaceContainerLowest: AppPalette.card,
    surfaceContainerLow: AppPalette.card,
    outlineVariant: AppPalette.outline,
  );
  return _build(
    scheme,
    const WarmColors(
      container: AppPalette.warmContainer,
      onContainer: AppPalette.onWarmContainer,
    ),
    cardColor: AppPalette.card,
  );
}

/// Dark theme -- RQ-NFR-006.
ThemeData buildDarkTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppPalette.sage,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppPalette.nightSage,
        onPrimary: AppPalette.nightGround,
        surface: AppPalette.nightGround,
        onSurface: AppPalette.nightInk,
        onSurfaceVariant: AppPalette.nightInkMuted,
        surfaceContainerLowest: AppPalette.nightCard,
        surfaceContainerLow: AppPalette.nightCard,
        outlineVariant: AppPalette.nightOutline,
      );
  return _build(
    scheme,
    const WarmColors(
      container: AppPalette.nightWarmContainer,
      onContainer: AppPalette.nightOnWarmContainer,
    ),
    cardColor: AppPalette.nightCard,
  );
}

// RQ-NFR-002 / RQ-NFR-006
ThemeData _build(
  ColorScheme scheme,
  WarmColors warm, {
  required Color cardColor,
}) {
  final control = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppShape.controlRadius),
  );
  final isDark = scheme.brightness == Brightness.dark;
  return ThemeData(
    colorScheme: scheme,
    fontFamily: AppShape.fontFamily,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [warm],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: AppShape.fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: isDark ? 0 : 1,
      shadowColor: scheme.onSurface.withAlpha(AppShape.softShadowAlpha),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppShape.cardRadius),
        side: isDark
            ? BorderSide(color: scheme.outlineVariant)
            : BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: control),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(shape: control),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: control),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: control),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppShape.controlRadius),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppShape.controlRadius),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
      backgroundColor: cardColor,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppShape.cardRadius),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppShape.controlRadius),
      ),
    ),
  );
}
