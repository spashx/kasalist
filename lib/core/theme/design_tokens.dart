// RQ-DSN-001 / RQ-DSN-003 / RQ-NFR-006 / DEC-DSN-001 / DEC-DSN-002 / DEC-DOS-004
// Design-system token module (FTR-DSN-001): global, semantic and component
// tiers. Only GlobalTokens holds raw values; semantic tokens alias global
// tokens and component tokens alias semantic tokens.
// Generated with Claude Code

import 'package:flutter/material.dart';

/// Global tier: the closed, curated set of raw values (FTR-DSN-001 §2).
/// Never read by widgets (DEC-DSN-002).
/// RQ-DSN-001 / DEC-DSN-001
abstract final class GlobalTokens {
  GlobalTokens._();

  // Colours (FTR-DSN-001 §2.1, values of DEC-DOS-004).
  static const Color colourSand100 = Color(0xFFF3EFE8);
  static const Color colourSand300 = Color(0xFFE3DDD2);
  static const Color colourWhite = Color(0xFFFFFFFF);
  static const Color colourBlack = Color(0xFF000000);
  static const Color colourSage600 = Color(0xFF3E6B57);
  static const Color colourSage300 = Color(0xFF8FC2A8);
  static const Color colourInk900 = Color(0xFF26302B);
  static const Color colourInk600 = Color(0xFF5F6B64);
  static const Color colourInk300 = Color(0xFFAEB8B2);
  static const Color colourInk100 = Color(0xFFE7ECE9);
  static const Color colourNight950 = Color(0xFF151A17);
  static const Color colourNight900 = Color(0xFF1E2520);
  static const Color colourNight800 = Color(0xFF2F3833);
  static const Color colourPeach100 = Color(0xFFFBEBDD);
  static const Color colourPeach200 = Color(0xFFF6D3B6);
  static const Color colourPeach800 = Color(0xFF3A2A1E);
  static const Color colourPeach900 = Color(0xFF6B3A16);

  // Typography (FTR-DSN-001 §2.2).
  static const String fontManrope = 'Manrope';
  static const double fontSize22 = 22;
  static const FontWeight fontWeight800 = FontWeight.w800;

  // Corner radii (FTR-DSN-001 §2.4).
  static const double radius8 = 8;
  static const double radius12 = 12;
  static const double radius16 = 16;
  static const double radius20 = 20;

  // Elevation and shadow (FTR-DSN-001 §2.4).
  static const double elevation0 = 0;
  static const double elevation1 = 1;
  static const int alpha18 = 18;
}

/// Semantic colour roles, one instance per theme (FTR-DSN-001 §2.1).
/// RQ-DSN-001 / RQ-DSN-003 / DEC-DSN-001
@immutable
class SemanticColors {
  const SemanticColors._({
    required this.surfaceBase,
    required this.surfaceElevated,
    required this.borderDefault,
    required this.textPrimary,
    required this.textSecondary,
    required this.textOnAccent,
    required this.accentDefault,
    required this.attentionContainer,
    required this.attentionOnContainer,
  });

  /// Light theme roles -- RQ-DSN-003.
  static const SemanticColors light = SemanticColors._(
    surfaceBase: GlobalTokens.colourSand100,
    surfaceElevated: GlobalTokens.colourWhite,
    borderDefault: GlobalTokens.colourSand300,
    textPrimary: GlobalTokens.colourInk900,
    textSecondary: GlobalTokens.colourInk600,
    textOnAccent: GlobalTokens.colourWhite,
    accentDefault: GlobalTokens.colourSage600,
    attentionContainer: GlobalTokens.colourPeach100,
    attentionOnContainer: GlobalTokens.colourPeach900,
  );

  /// Dark theme roles -- RQ-DSN-003.
  static const SemanticColors dark = SemanticColors._(
    surfaceBase: GlobalTokens.colourNight950,
    surfaceElevated: GlobalTokens.colourNight900,
    borderDefault: GlobalTokens.colourNight800,
    textPrimary: GlobalTokens.colourInk100,
    textSecondary: GlobalTokens.colourInk300,
    textOnAccent: GlobalTokens.colourNight950,
    accentDefault: GlobalTokens.colourSage300,
    attentionContainer: GlobalTokens.colourPeach800,
    attentionOnContainer: GlobalTokens.colourPeach200,
  );

  /// Ground of screens (`ColorScheme.surface`).
  final Color surfaceBase;

  /// Cards, dialogs, inputs and chips.
  final Color surfaceElevated;

  /// Outlines (`ColorScheme.outlineVariant`).
  final Color borderDefault;

  /// Main text (`ColorScheme.onSurface`).
  final Color textPrimary;

  /// Secondary text (`ColorScheme.onSurfaceVariant`).
  final Color textSecondary;

  /// Text on the accent colour (`ColorScheme.onPrimary`).
  final Color textOnAccent;

  /// Brand and primary interactive colour (`ColorScheme.primary`).
  final Color accentDefault;

  /// Warm attention container (alerts, next action).
  final Color attentionContainer;

  /// Text on the attention container.
  final Color attentionOnContainer;
}

/// Semantic tier for theme-independent roles (FTR-DSN-001 §2).
/// RQ-DSN-001 / DEC-DSN-001
abstract final class SemanticTokens {
  SemanticTokens._();

  /// Seed of the Material 3 colour scheme in both themes (DEC-DOS-004).
  static const Color colourSeed = GlobalTokens.colourSage600;

  // Typography.
  static const String fontFamily = GlobalTokens.fontManrope;
  static const double textAppBarTitleSize = GlobalTokens.fontSize22;
  static const FontWeight textAppBarTitleWeight = GlobalTokens.fontWeight800;

  // Geometry.
  static const double radiusSmall = GlobalTokens.radius8;
  static const double radiusMedium = GlobalTokens.radius12;
  static const double radiusControl = GlobalTokens.radius16;
  static const double radiusCard = GlobalTokens.radius20;
  static const double elevationFlat = GlobalTokens.elevation0;
  static const double elevationSoft = GlobalTokens.elevation1;
  static const int shadowAlpha = GlobalTokens.alpha18;
}

/// Component tier: usages inside one component's anatomy (FTR-DSN-001 §4).
/// RQ-DSN-001 / DEC-DSN-001
abstract final class ComponentTokens {
  ComponentTokens._();

  static const double cardCorner = SemanticTokens.radiusCard;
  static const double controlCorner = SemanticTokens.radiusControl;
}
