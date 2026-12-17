// RQ-NFR-004 / DEC-SCR-011
// Keyboard shortcut activators of the home screen (Windows / hardware keyboard).
// Generated with Claude Code

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

/// Keyboard shortcuts of the main screen -- RQ-NFR-004 / DEC-SCR-011.
abstract final class AppShortcuts {
  AppShortcuts._();

  /// Ctrl+N: create a new item.
  static const SingleActivator newItem = SingleActivator(
    LogicalKeyboardKey.keyN,
    control: true,
  );

  /// Ctrl+F: focus the search field.
  static const SingleActivator search = SingleActivator(
    LogicalKeyboardKey.keyF,
    control: true,
  );

  /// Escape: cancel the multi-selection.
  static const SingleActivator cancelSelection = SingleActivator(
    LogicalKeyboardKey.escape,
  );

  /// Delete: delete the selected items (after confirmation).
  static const SingleActivator deleteSelection = SingleActivator(
    LogicalKeyboardKey.delete,
  );
}
