// RQ-DSN-001 / RQ-DSN-003 / RQ-NFR-006 / DEC-DSN-001 / DEC-DSN-002 / DEC-DOS-004 / RQ-NFR-002
// Token tiers of the design system: value preservation, light/dark parity,
// contrast and theme wiring.
// Generated with Claude Code

import 'dart:math' as math;

import 'package:flutins/core/theme/app_theme.dart';
import 'package:flutins/core/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x minimum contrast for body text (RQ-DSN-003).
const double _minContrast = 4.5;

// Values held by the former `AppPalette` / `AppShape` (DEC-DOS-004), kept to
// prove that the restructuring changes no rendered value.
const Color _sand = Color(0xFFF3EFE8);
const Color _white = Color(0xFFFFFFFF);
const Color _sage = Color(0xFF3E6B57);
const Color _ink = Color(0xFF26302B);
const Color _inkMuted = Color(0xFF5F6B64);
const Color _outline = Color(0xFFE3DDD2);
const Color _warmContainer = Color(0xFFFBEBDD);
const Color _onWarmContainer = Color(0xFF6B3A16);
const Color _nightGround = Color(0xFF151A17);
const Color _nightCard = Color(0xFF1E2520);
const Color _nightSage = Color(0xFF8FC2A8);
const Color _nightInk = Color(0xFFE7ECE9);
const Color _nightInkMuted = Color(0xFFAEB8B2);
const Color _nightOutline = Color(0xFF2F3833);
const Color _nightWarmContainer = Color(0xFF3A2A1E);
const Color _nightOnWarmContainer = Color(0xFFF6D3B6);
const String _manrope = 'Manrope';
const double _cardRadius = 20;
const double _controlRadius = 16;

// RQ-DSN-003
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

// RQ-DSN-003: text / surface pairs of a semantic colour set.
Map<String, (Color, Color)> _textPairs(SemanticColors c) => {
  'primary text on base surface': (c.textPrimary, c.surfaceBase),
  'secondary text on base surface': (c.textSecondary, c.surfaceBase),
  'secondary text on elevated surface': (c.textSecondary, c.surfaceElevated),
  'on-accent text on accent': (c.textOnAccent, c.accentDefault),
  'accent on base surface': (c.accentDefault, c.surfaceBase),
  'attention text on attention container': (
    c.attentionOnContainer,
    c.attentionContainer,
  ),
};

// RQ-DSN-001 / RQ-DSN-003
void main() {
  group('Semantic colours keep the Sérénité values -- RQ-DSN-001', () {
    test('Given the light set, When read, Then former light values', () {
      const c = SemanticColors.light;
      expect(c.surfaceBase, _sand);
      expect(c.surfaceElevated, _white);
      expect(c.borderDefault, _outline);
      expect(c.textPrimary, _ink);
      expect(c.textSecondary, _inkMuted);
      expect(c.textOnAccent, _white);
      expect(c.accentDefault, _sage);
      expect(c.attentionContainer, _warmContainer);
      expect(c.attentionOnContainer, _onWarmContainer);
    });

    test('Given the dark set, When read, Then former dark values', () {
      const c = SemanticColors.dark;
      expect(c.surfaceBase, _nightGround);
      expect(c.surfaceElevated, _nightCard);
      expect(c.borderDefault, _nightOutline);
      expect(c.textPrimary, _nightInk);
      expect(c.textSecondary, _nightInkMuted);
      expect(c.textOnAccent, _nightGround);
      expect(c.accentDefault, _nightSage);
      expect(c.attentionContainer, _nightWarmContainer);
      expect(c.attentionOnContainer, _nightOnWarmContainer);
    });
  });

  group('Text contrast in both themes -- RQ-DSN-003', () {
    for (final (name, set) in [
      ('light', SemanticColors.light),
      ('dark', SemanticColors.dark),
    ]) {
      for (final entry in _textPairs(set).entries) {
        test('Given the $name ${entry.key}, When measured, Then >= 4.5:1', () {
          final (fg, bg) = entry.value;
          expect(_contrast(fg, bg), greaterThanOrEqualTo(_minContrast));
        });
      }
    }
  });

  group('Themes built from tokens -- RQ-DSN-001 / DEC-DSN-002', () {
    test('Given the light theme, When built, Then semantic light tokens', () {
      final theme = buildLightTheme();
      expect(theme.textTheme.bodyMedium!.fontFamily, _manrope);
      expect(theme.scaffoldBackgroundColor, SemanticColors.light.surfaceBase);
      expect(theme.colorScheme.primary, SemanticColors.light.accentDefault);
      expect(
        theme.colorScheme.outlineVariant,
        SemanticColors.light.borderDefault,
      );
      expect(theme.cardTheme.color, SemanticColors.light.surfaceElevated);
      expect(theme.cardTheme.elevation, SemanticTokens.elevationSoft);
      final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(_cardRadius));
    });

    test('Given the dark theme, When built, Then semantic dark tokens', () {
      final theme = buildDarkTheme();
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, SemanticColors.dark.surfaceBase);
      expect(theme.colorScheme.primary, SemanticColors.dark.accentDefault);
      expect(theme.cardTheme.elevation, SemanticTokens.elevationFlat);
    });

    test('Given the shape tokens, When read, Then former radii', () {
      expect(SemanticTokens.radiusCard, _cardRadius);
      expect(SemanticTokens.radiusControl, _controlRadius);
      expect(SemanticTokens.fontFamily, _manrope);
    });
  });
}
