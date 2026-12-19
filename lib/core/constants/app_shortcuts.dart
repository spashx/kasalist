// RQ-NFR-004 / DEC-SCR-011 / RQ-NFR-007 / DEC-DET-008
// Keyboard shortcut activators of the home screen, the detail view and the
// item form (Windows / hardware keyboard).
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

  /// Ctrl+S: save the item form -- RQ-NFR-007 / DEC-DET-008.
  static const SingleActivator saveItem = SingleActivator(
    LogicalKeyboardKey.keyS,
    control: true,
  );

  /// Ctrl+E: edit the displayed item -- RQ-NFR-007 / DEC-DET-008.
  static const SingleActivator editItem = SingleActivator(
    LogicalKeyboardKey.keyE,
    control: true,
  );

  /// Ctrl+D: duplicate the displayed item -- RQ-NFR-007 / DEC-DET-008.
  static const SingleActivator duplicateItem = SingleActivator(
    LogicalKeyboardKey.keyD,
    control: true,
  );

  /// Alt+Left: previous item in the detail view -- RQ-NFR-007 / RQ-DET-007 / DEC-DET-008.
  static const SingleActivator previousItem = SingleActivator(
    LogicalKeyboardKey.arrowLeft,
    alt: true,
  );

  /// Alt+Right: next item in the detail view -- RQ-NFR-007 / RQ-DET-007 / DEC-DET-008.
  static const SingleActivator nextItem = SingleActivator(
    LogicalKeyboardKey.arrowRight,
    alt: true,
  );
}
