// RQ-NFR-001 / DEC-NFR-009 / DEC-NFR-011 / RQ-DSN-001
// Single source of truth for all application-wide constants.
// No string or numeric literal may be duplicated inline across the codebase.

import '../theme/design_tokens.dart';

/// Application-level identity constants (DEC-NFR-011) -- RQ-NFR-001.
abstract final class AppConstants {
  AppConstants._();

  /// User-visible product name (RQ-NFR-008 / DEC-NFR-026).
  static const String appName = 'KasaList';

  /// Android application id, kept from the former product name so that
  /// installed versions upgrade in place (RQ-NFR-008 / DEC-NFR-028).
  static const String packageId = 'com.spashx.flutins';

  // -------------------------------------------------------------------------
  // Layout
  // -------------------------------------------------------------------------

  /// Outer horizontal / vertical padding for scrollable form screens.
  static const double formPadding = SemanticTokens.spaceDefault;

  /// Vertical gap between consecutive form fields.
  static const double formFieldSpacing = SemanticTokens.spaceMedium;

  /// Vertical gap before a new form section heading.
  static const double formSectionSpacing = SemanticTokens.spaceLoose;

  /// Border radius of the form photo tiles and main-photo placeholder, which
  /// are not cards under RQ-NFR-006 (card radius 20-24 is ComponentTokens.cardCorner).
  static const double photoTileRadius = ComponentTokens.photoTileCorner;

  /// Height of the main-photo placeholder card in the item form.
  static const double photoPlaceholderHeight =
      SemanticTokens.mediaPlaceholderHeight;

  /// Vertical gap between list tile items on the home screen.
  static const double listItemSpacing = SemanticTokens.spaceNone;
}
