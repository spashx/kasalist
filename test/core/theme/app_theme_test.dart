// RQ-NFR-006 / RQ-DSN-003 / DEC-DOS-004 / DEC-DSN-001 / RQ-NFR-002
// Contrast ratios of the "Sérénité" palette and theme wiring.
// Generated with Claude Code

import 'dart:math' as math;

import 'package:flutins/core/theme/app_theme.dart';
import 'package:flutins/core/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x minimum contrast for body text.
const double _minContrast = 4.5;

// RQ-NFR-006
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

// RQ-NFR-006
void main() {
  group('Palette contrast -- RQ-NFR-006', () {
    final pairs = <String, (Color, Color)>{
      'ink on sand': (
        SemanticColors.light.textPrimary,
        SemanticColors.light.surfaceBase,
      ),
      'muted ink on sand': (
        SemanticColors.light.textSecondary,
        SemanticColors.light.surfaceBase,
      ),
      'muted ink on card': (
        SemanticColors.light.textSecondary,
        SemanticColors.light.surfaceElevated,
      ),
      'white on sage': (
        SemanticColors.light.surfaceElevated,
        SemanticColors.light.accentDefault,
      ),
      'sage on sand': (
        SemanticColors.light.accentDefault,
        SemanticColors.light.surfaceBase,
      ),
      'warm text on warm container': (
        SemanticColors.light.attentionOnContainer,
        SemanticColors.light.attentionContainer,
      ),
      'night ink on night ground': (
        SemanticColors.dark.textPrimary,
        SemanticColors.dark.surfaceBase,
      ),
      'night muted on night card': (
        SemanticColors.dark.textSecondary,
        SemanticColors.dark.surfaceElevated,
      ),
      'night ground on night sage': (
        SemanticColors.dark.surfaceBase,
        SemanticColors.dark.accentDefault,
      ),
      'night warm text on container': (
        SemanticColors.dark.attentionOnContainer,
        SemanticColors.dark.attentionContainer,
      ),
    };
    for (final entry in pairs.entries) {
      test('Given ${entry.key}, When measured, Then contrast >= 4.5:1', () {
        final (fg, bg) = entry.value;
        expect(_contrast(fg, bg), greaterThanOrEqualTo(_minContrast));
      });
    }
  });

  group('Themes -- RQ-NFR-006', () {
    test('Given the light theme, When built, Then Manrope, sand ground, sage '
        'primary and warm colours are set', () {
      final theme = buildLightTheme();
      expect(theme.textTheme.bodyMedium!.fontFamily, SemanticTokens.fontFamily);
      expect(theme.scaffoldBackgroundColor, SemanticColors.light.surfaceBase);
      expect(theme.colorScheme.primary, SemanticColors.light.accentDefault);
      expect(
        theme.extension<WarmColors>()!.container,
        SemanticColors.light.attentionContainer,
      );
    });

    test('Given the dark theme, When built, Then night colours are used', () {
      final theme = buildDarkTheme();
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, SemanticColors.dark.accentDefault);
      expect(theme.scaffoldBackgroundColor, SemanticColors.dark.surfaceBase);
    });
  });
}
