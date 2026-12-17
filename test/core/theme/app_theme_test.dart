// RQ-NFR-006 / DEC-DOS-004
// Contrast ratios of the "Sérénité" palette and theme wiring.
// Generated with Claude Code

import 'dart:math' as math;

import 'package:flutins/core/theme/app_theme.dart';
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
      'ink on sand': (AppPalette.ink, AppPalette.sand),
      'muted ink on sand': (AppPalette.inkMuted, AppPalette.sand),
      'muted ink on card': (AppPalette.inkMuted, AppPalette.card),
      'white on sage': (AppPalette.card, AppPalette.sage),
      'sage on sand': (AppPalette.sage, AppPalette.sand),
      'warm text on warm container': (
        AppPalette.onWarmContainer,
        AppPalette.warmContainer,
      ),
      'night ink on night ground': (
        AppPalette.nightInk,
        AppPalette.nightGround,
      ),
      'night muted on night card': (
        AppPalette.nightInkMuted,
        AppPalette.nightCard,
      ),
      'night ground on night sage': (
        AppPalette.nightGround,
        AppPalette.nightSage,
      ),
      'night warm text on container': (
        AppPalette.nightOnWarmContainer,
        AppPalette.nightWarmContainer,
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
      expect(theme.textTheme.bodyMedium!.fontFamily, AppShape.fontFamily);
      expect(theme.scaffoldBackgroundColor, AppPalette.sand);
      expect(theme.colorScheme.primary, AppPalette.sage);
      expect(
        theme.extension<WarmColors>()!.container,
        AppPalette.warmContainer,
      );
    });

    test('Given the dark theme, When built, Then night colours are used', () {
      final theme = buildDarkTheme();
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppPalette.nightSage);
      expect(theme.scaffoldBackgroundColor, AppPalette.nightGround);
    });
  });
}
