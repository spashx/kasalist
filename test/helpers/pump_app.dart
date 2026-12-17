// RQ-LNG-001 / DEC-LNG-001
// Wraps a widget under test with the localization delegates (ADR-LNG-001).
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';

/// English is the default test locale: v1 widget tests assert English text.
const Locale testLocale = Locale('en');

/// MaterialApp with the app localizations, for widget tests.
/// RQ-LNG-001
Widget localizedApp(Widget home, {Locale locale = testLocale}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );
}
