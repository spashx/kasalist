// RQ-EXP-008 / RQ-EXP-010 / RQ-NFR-006 / RQ-DSN-001 / DEC-EXP-017 / DEC-EXP-018 / ADR-DSN-001
// Visual style of the PDF report: palette from the light semantic colours,
// type scale from the report tokens, Manrope with a Roboto glyph fallback.
// Generated with Claude Code

import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/theme/design_tokens.dart';

/// Font files embedded in the report: Manrope regular, bold and heading,
/// Roboto regular and bold as glyph fallback -- RQ-EXP-008 / DEC-EXP-017.
class PdfFontData {
  const PdfFontData({
    required this.regular,
    required this.bold,
    required this.heading,
    required this.fallbackRegular,
    required this.fallbackBold,
  });

  final ByteData regular;
  final ByteData bold;
  final ByteData heading;
  final ByteData fallbackRegular;
  final ByteData fallbackBold;
}

/// Report palette: print always uses the light semantic roles
/// -- RQ-EXP-010 / RQ-NFR-006 / DEC-EXP-018.
abstract final class ReportColors {
  ReportColors._();

  static const SemanticColors _roles = SemanticColors.light;

  /// Cover band, table header rows, grand total, headings accents.
  static final PdfColor accent = _pdf(_roles.accentDefault);

  /// Text on [accent].
  static final PdfColor onAccent = _pdf(_roles.textOnAccent);

  /// Zebra rows, boxes and room bands (warm sand).
  static final PdfColor ground = _pdf(_roles.surfaceBase);

  /// Rules, frames and subtotal rows.
  static final PdfColor border = _pdf(_roles.borderDefault);
  static final PdfColor text = _pdf(_roles.textPrimary);
  static final PdfColor textMuted = _pdf(_roles.textSecondary);

  // RQ-EXP-010 / DEC-EXP-018
  static PdfColor _pdf(Color colour) => PdfColor.fromInt(colour.toARGB32());
}

/// Theme and text styles of the report -- RQ-EXP-010 / DEC-EXP-017 /
/// DEC-EXP-018.
class ReportStyle {
  /// Builds the styles; without [fonts] the PDF standard fonts are used
  /// (tests).
  factory ReportStyle(PdfFontData? fonts) {
    pw.Font? load(ByteData? data) => data == null ? null : pw.Font.ttf(data);
    final regular = load(fonts?.regular);
    final bold = load(fonts?.bold);
    final heading = load(fonts?.heading);
    final regularFallback = [?load(fonts?.fallbackRegular)];
    final boldFallback = [?load(fonts?.fallbackBold)];

    pw.TextStyle text(double size, {bool strong = false, PdfColor? color}) =>
        pw.TextStyle(
          fontSize: size,
          color: color ?? ReportColors.text,
          fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontFallback: strong ? boldFallback : regularFallback,
        );

    pw.TextStyle title(double size) => pw.TextStyle(
      fontSize: size,
      color: ReportColors.text,
      fontWeight: pw.FontWeight.bold,
      font: heading,
      fontNormal: heading,
      fontBold: heading,
      fontFallback: boldFallback,
    );

    return ReportStyle._(
      theme: fonts == null
          ? pw.ThemeData()
          : pw.ThemeData.withFont(
              base: regular,
              bold: bold,
              fontFallback: regularFallback,
            ),
      caption: text(SemanticTokens.reportTextCaption),
      captionBold: text(SemanticTokens.reportTextCaption, strong: true),
      table: text(SemanticTokens.reportTextTable),
      tableBold: text(SemanticTokens.reportTextTable, strong: true),
      body: text(SemanticTokens.reportTextBody),
      bodyBold: text(SemanticTokens.reportTextBody, strong: true),
      subtitle: text(SemanticTokens.reportTextSubtitle, strong: true),
      heading: title(SemanticTokens.reportTextHeading),
      figure: title(SemanticTokens.reportTextFigure),
      display: title(SemanticTokens.reportTextDisplay),
    );
  }

  const ReportStyle._({
    required this.theme,
    required this.caption,
    required this.captionBold,
    required this.table,
    required this.tableBold,
    required this.body,
    required this.bodyBold,
    required this.subtitle,
    required this.heading,
    required this.figure,
    required this.display,
  });

  /// Document theme: Manrope with the Roboto fallback.
  final pw.ThemeData theme;

  /// Running header, footer, field labels, notes.
  final pw.TextStyle caption;
  final pw.TextStyle captionBold;

  /// Table cells.
  final pw.TextStyle table;
  final pw.TextStyle tableBold;

  /// Property values and paragraphs.
  final pw.TextStyle body;
  final pw.TextStyle bodyBold;

  /// Sub-section titles.
  final pw.TextStyle subtitle;

  /// Section and item titles (Manrope heading weight).
  final pw.TextStyle heading;

  /// Key figures.
  final pw.TextStyle figure;

  /// Cover title.
  final pw.TextStyle display;
}
