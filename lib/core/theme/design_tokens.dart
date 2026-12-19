// RQ-DSN-001 / RQ-DSN-003 / RQ-NFR-006 / DEC-DSN-001 / DEC-DSN-002 / DEC-DOS-004 / RQ-EXP-010 / DEC-EXP-018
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

  // Printed report type scale, in PDF points (FTR-DSN-001 §2.2, RQ-EXP-010).
  static const double fontSize8 = 8;
  static const double fontSize9 = 9;
  static const double fontSize10 = 10;
  static const double fontSize12 = 12;
  static const double fontSize18 = 18;
  static const double fontSize30 = 30;
  static const FontWeight fontWeight800 = FontWeight.w800;

  // Corner radii (FTR-DSN-001 §2.4).
  static const double radius8 = 8;
  static const double radius12 = 12;
  static const double radius16 = 16;
  static const double radius20 = 20;

  // Elevation and shadow (FTR-DSN-001 §2.4).
  static const double elevation0 = 0;
  static const double elevation1 = 1;
  static const double elevation4 = 4;
  static const int alpha18 = 18;
  static const int alpha30 = 30;

  // Spacing scale, base unit 4 (FTR-DSN-001 §2.3).
  static const double space0 = 0;
  static const double space2 = 2;
  static const double space4 = 4;
  static const double space6 = 6;
  static const double space8 = 8;
  static const double space10 = 10;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;

  // Stroke widths (FTR-DSN-001 §2.4).
  static const double stroke1 = 1;
  static const double stroke2 = 2;
  static const double stroke8 = 8;

  // Icon sizes (FTR-DSN-001 §2.5).
  static const double icon16 = 16;
  static const double icon18 = 18;
  static const double icon32 = 32;
  static const double icon36 = 36;
  static const double icon48 = 48;
  static const double icon72 = 72;
  static const double icon96 = 96;

  // Box and layout dimensions (FTR-DSN-001 §2.3).
  static const double size20 = 20;
  static const double size36 = 36;
  static const double size40 = 40;
  static const double size56 = 56;
  static const double size72 = 72;
  static const double size76 = 76;
  static const double size88 = 88;
  static const double size124 = 124;
  static const double size140 = 140;
  static const double size156 = 156;
  static const double size160 = 160;
  static const double size220 = 220;
  static const double size240 = 240;
  static const double size360 = 360;
  static const double size420 = 420;
  static const double size600 = 600;
  static const double size720 = 720;
  static const double size840 = 840;

  // Motion (FTR-DSN-001 §2.6).
  static const Duration duration250 = Duration(milliseconds: 250);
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

  /// Floating popups (autocomplete options).
  static const double elevationRaised = GlobalTokens.elevation4;
  static const int shadowAlpha = GlobalTokens.alpha18;
  static const double strokeHairline = GlobalTokens.stroke1;
  static const double strokeEmphasis = GlobalTokens.stroke2;
  static const double strokeRing = GlobalTokens.stroke8;

  /// Alpha of a tint drawn with the attention text colour.
  static const int attentionTintAlpha = GlobalTokens.alpha30;

  /// Immersive (photo viewer) ground and foreground, theme-independent.
  static const Color surfaceImmersive = GlobalTokens.colourBlack;
  static const Color textOnImmersive = GlobalTokens.colourWhite;

  // Spacing.
  static const double spaceNone = GlobalTokens.space0;
  static const double spaceHairline = GlobalTokens.space2;
  static const double spaceTight = GlobalTokens.space4;

  /// Off-scale step kept to preserve the settings field rendering.
  static const double spaceCompact = GlobalTokens.space6;
  static const double spaceSmall = GlobalTokens.space8;

  /// Off-scale step kept to preserve the current chip and overlap rendering.
  static const double spaceSnug = GlobalTokens.space10;
  static const double spaceMedium = GlobalTokens.space12;
  static const double spaceDefault = GlobalTokens.space16;
  static const double spaceLoose = GlobalTokens.space24;

  // Icons.
  static const double iconSmall = GlobalTokens.icon16;
  static const double iconMedium = GlobalTokens.icon18;
  static const double iconLarge = GlobalTokens.icon32;
  static const double iconXLarge = GlobalTokens.icon36;
  static const double iconHeroSmall = GlobalTokens.icon48;
  static const double iconHero = GlobalTokens.icon72;
  static const double iconHeroLarge = GlobalTokens.icon96;

  // Media and indicator boxes.
  static const double indicatorSmall = GlobalTokens.size20;
  static const double iconBox = GlobalTokens.size36;
  static const double thumbnailSmall = GlobalTokens.size40;

  /// Height of a compact row such as an inline loading row.
  static const double layoutRowCompact = GlobalTokens.size40;
  static const double thumbnailMedium = GlobalTokens.size56;
  static const double thumbnailLarge = GlobalTokens.size72;
  static const double indicatorRing = GlobalTokens.size76;
  static const double mediaPlaceholderHeight = GlobalTokens.size160;
  static const double mediaPreviewMaxHeight = GlobalTokens.size360;

  // Layout.
  static const double layoutFabClearance = GlobalTokens.size88;
  static const double layoutStripHeight = GlobalTokens.size124;
  static const double layoutLabelWidth = GlobalTokens.size140;
  static const double layoutStripCardWidth = GlobalTokens.size156;
  static const double layoutGridMaxExtent = GlobalTokens.size220;
  static const double layoutPopupMaxHeight = GlobalTokens.size240;
  static const double layoutTextMaxWidth = GlobalTokens.size420;
  static const double layoutBreakpointCompact = GlobalTokens.size600;
  static const double layoutContentMaxWidth = GlobalTokens.size720;
  static const double layoutBreakpointMasterDetail = GlobalTokens.size840;

  // Motion.
  static const Duration motionPage = GlobalTokens.duration250;

  // Printed report, in PDF points (FTR-DSN-001 §4 Printed report,
  // RQ-EXP-010 / DEC-EXP-018). Print always uses SemanticColors.light.

  /// Running header, footer, table notes and field labels.
  static const double reportTextCaption = GlobalTokens.fontSize8;

  /// Table cells.
  static const double reportTextTable = GlobalTokens.fontSize9;

  /// Property values and paragraphs.
  static const double reportTextBody = GlobalTokens.fontSize10;

  /// Sub-section titles (photos, documents) and cover subtitle.
  static const double reportTextSubtitle = GlobalTokens.fontSize12;

  /// Section and item titles.
  static const double reportTextHeading = GlobalTokens.fontSize18;

  /// Key figures of the cover and of the item sheet.
  static const double reportTextFigure = GlobalTokens.fontSize22;

  /// Cover title.
  static const double reportTextDisplay = GlobalTokens.fontSize30;

  /// Page margin of every report page except the full-bleed cover.
  static const double reportPageMargin = GlobalTokens.size40;

  /// Width of the main photo frame of an item sheet.
  static const double reportPhotoFrameWidth = GlobalTokens.size240;

  /// Height of the main photo frame of an item sheet.
  static const double reportPhotoFrameHeight = GlobalTokens.size220;

  /// Height of an additional photo tile of an item sheet.
  static const double reportPhotoTileHeight = GlobalTokens.size124;
}

/// Component tier: usages inside one component's anatomy (FTR-DSN-001 §4).
/// RQ-DSN-001 / DEC-DSN-001
abstract final class ComponentTokens {
  ComponentTokens._();

  static const double cardCorner = SemanticTokens.radiusCard;
  static const double controlCorner = SemanticTokens.radiusControl;

  /// Form photo tiles are not cards (RQ-NFR-006, TASK-MIG-022).
  static const double photoTileCorner = SemanticTokens.radiusSmall;
}
