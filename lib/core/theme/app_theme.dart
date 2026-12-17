// RQ-NFR-002 / RQ-NFR-006 / RQ-DSN-001 / DEC-NFR-015 / DEC-DOS-004 / DEC-DSN-002
// "Sérénité" visual identity: sand ground, sage accent, bundled Manrope,
// soft rounded components, light and dark themes, built from the
// design-system tokens of design_tokens.dart (FTR-DSN-001).
// Generated with Claude Code

import 'package:flutter/material.dart';

import 'design_tokens.dart';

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

/// Light theme -- RQ-NFR-006 / RQ-DSN-003.
ThemeData buildLightTheme() =>
    _fromTokens(SemanticColors.light, Brightness.light);

/// Dark theme -- RQ-NFR-006 / RQ-DSN-003.
ThemeData buildDarkTheme() => _fromTokens(SemanticColors.dark, Brightness.dark);

/// Maps a semantic colour set onto a Material 3 scheme -- DEC-DSN-002.
/// RQ-NFR-006 / RQ-DSN-001
ThemeData _fromTokens(SemanticColors c, Brightness brightness) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: SemanticTokens.colourSeed,
        brightness: brightness,
      ).copyWith(
        primary: c.accentDefault,
        onPrimary: c.textOnAccent,
        surface: c.surfaceBase,
        onSurface: c.textPrimary,
        onSurfaceVariant: c.textSecondary,
        surfaceContainerLowest: c.surfaceElevated,
        surfaceContainerLow: c.surfaceElevated,
        outlineVariant: c.borderDefault,
      );
  return _build(
    scheme,
    WarmColors(
      container: c.attentionContainer,
      onContainer: c.attentionOnContainer,
    ),
    cardColor: c.surfaceElevated,
  );
}

// RQ-NFR-002 / RQ-NFR-006
ThemeData _build(
  ColorScheme scheme,
  WarmColors warm, {
  required Color cardColor,
}) {
  final control = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(ComponentTokens.controlCorner),
  );
  final isDark = scheme.brightness == Brightness.dark;
  return ThemeData(
    colorScheme: scheme,
    fontFamily: SemanticTokens.fontFamily,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [warm],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: SemanticTokens.elevationFlat,
      scrolledUnderElevation: SemanticTokens.elevationFlat,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: SemanticTokens.fontFamily,
        fontSize: SemanticTokens.textAppBarTitleSize,
        fontWeight: SemanticTokens.textAppBarTitleWeight,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: isDark
          ? SemanticTokens.elevationFlat
          : SemanticTokens.elevationSoft,
      shadowColor: scheme.onSurface.withAlpha(SemanticTokens.shadowAlpha),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ComponentTokens.cardCorner),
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
        borderRadius: BorderRadius.circular(ComponentTokens.controlCorner),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(ComponentTokens.controlCorner),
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
        borderRadius: BorderRadius.circular(ComponentTokens.cardCorner),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ComponentTokens.controlCorner),
      ),
    ),
  );
}
