// RQ-EXP-010 / RQ-EXP-008 / RQ-DSN-001 / DEC-EXP-017 / DEC-EXP-018
// Unit tests for ReportStyle and ReportColors: design-token palette, type
// scale and embedded fonts with fallback.
// Generated with Claude Code

import 'dart:io';
import 'dart:typed_data';

import 'package:flutins/core/theme/design_tokens.dart';
import 'package:flutins/data/services/report/report_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

// RQ-EXP-010 / DEC-EXP-017
ByteData _font(String name) =>
    ByteData.sublistView(File('assets/fonts/$name').readAsBytesSync());

// RQ-EXP-010 / DEC-EXP-017
PdfFontData _fonts() => PdfFontData(
  regular: _font('Manrope-400.ttf'),
  bold: _font('Manrope-700.ttf'),
  heading: _font('Manrope-800.ttf'),
  fallbackRegular: _font('Roboto-Regular.ttf'),
  fallbackBold: _font('Roboto-Bold.ttf'),
);

// RQ-EXP-010 / DEC-EXP-017 / DEC-EXP-018
void main() {
  group('ReportColors -- RQ-EXP-010 / DEC-EXP-018', () {
    test('Given the light semantic roles, When the report palette is read, '
        'Then accent, ground, border and text colours equal the tokens', () {
      const roles = SemanticColors.light;

      expect(ReportColors.accent.toInt(), roles.accentDefault.toARGB32());
      expect(ReportColors.onAccent.toInt(), roles.textOnAccent.toARGB32());
      expect(ReportColors.ground.toInt(), roles.surfaceBase.toARGB32());
      expect(ReportColors.border.toInt(), roles.borderDefault.toARGB32());
      expect(ReportColors.text.toInt(), roles.textPrimary.toARGB32());
      expect(ReportColors.textMuted.toInt(), roles.textSecondary.toARGB32());
    });
  });

  group('ReportStyle -- RQ-EXP-010 / RQ-EXP-008 / DEC-EXP-017', () {
    test('Given no font data, When the style is built, Then the type scale '
        'comes from the report tokens and headings are bold', () {
      final style = ReportStyle(null);

      expect(style.caption.fontSize, SemanticTokens.reportTextCaption);
      expect(style.table.fontSize, SemanticTokens.reportTextTable);
      expect(style.body.fontSize, SemanticTokens.reportTextBody);
      expect(style.subtitle.fontSize, SemanticTokens.reportTextSubtitle);
      expect(style.heading.fontSize, SemanticTokens.reportTextHeading);
      expect(style.figure.fontSize, SemanticTokens.reportTextFigure);
      expect(style.display.fontSize, SemanticTokens.reportTextDisplay);
      expect(style.heading.fontWeight, pw.FontWeight.bold);
    });

    test('Given the Manrope and Roboto files, When the style is built, Then '
        'the theme uses Manrope with a Roboto fallback per weight', () {
      final style = ReportStyle(_fonts());
      final base = style.theme.defaultTextStyle;

      expect(base.fontNormal, isA<pw.TtfFont>());
      expect(base.fontBold, isA<pw.TtfFont>());
      expect(base.fontFallback, hasLength(1));
      expect(style.body.fontFallback, hasLength(1));
      expect(style.bodyBold.fontFallback, hasLength(1));
      expect(
        identical(
          style.body.fontFallback.single,
          style.bodyBold.fontFallback.single,
        ),
        isFalse,
      );
      expect(style.heading.fontNormal, isNot(same(base.fontNormal)));
    });
  });
}
