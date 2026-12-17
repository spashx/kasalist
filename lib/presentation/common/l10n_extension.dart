// RQ-LNG-001 / DEC-LNG-001
// Short accessor for the generated localizations.
// Generated with Claude Code

import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

/// `context.l10n.someKey` instead of `AppLocalizations.of(context).someKey`.
/// RQ-LNG-001
extension L10nContext on BuildContext {
  // RQ-LNG-001
  AppLocalizations get l10n => AppLocalizations.of(this);
}
