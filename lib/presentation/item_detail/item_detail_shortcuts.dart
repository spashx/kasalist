// RQ-NFR-007 / RQ-DET-007 / RQ-OBJ-009 / RQ-OBJ-017 / DEC-DET-008
// Keyboard shortcuts of the detail view: Ctrl+E edit, Ctrl+D duplicate,
// Alt+Left / Alt+Right previous / next item.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_shortcuts.dart';
import '../../core/router/app_routes.dart';
import 'adjacent_items_provider.dart';
import 'item_detail_actions.dart';
import 'item_detail_provider.dart';

// Commands bound by [ItemDetailShortcuts] -- RQ-NFR-007 / DEC-DET-008.
enum _DetailCommand { edit, duplicate, previous, next }

// RQ-NFR-007 / DEC-DET-008
class _DetailIntent extends Intent {
  const _DetailIntent(this.command);

  final _DetailCommand command;
}

/// Action that is disabled -- so that the key event goes on to the next
/// handler (a text field) -- when [_enabled] is false (RQ-NFR-007 / DEC-DET-008).
class _DetailAction extends Action<_DetailIntent> {
  _DetailAction(this._enabled, this._run);

  final bool Function(_DetailCommand command) _enabled;
  final void Function(_DetailCommand command) _run;

  // RQ-NFR-007 / DEC-DET-008
  @override
  bool isEnabled(_DetailIntent intent) => _enabled(intent.command);

  // RQ-NFR-007 / DEC-DET-008
  @override
  Object? invoke(_DetailIntent intent) {
    _run(intent.command);
    return null;
  }
}

/// Binds the detail shortcuts of RQ-NFR-007 around [child] for the item
/// [itemId]; with a null [itemId] every shortcut is disabled -- DEC-DET-008.
///
/// [child] must contain the focused node (an autofocused `Focus`).
/// [onNavigate] moves to an adjacent item (DEC-DET-005).
class ItemDetailShortcuts extends ConsumerWidget {
  const ItemDetailShortcuts({
    super.key,
    required this.itemId,
    required this.onNavigate,
    required this.child,
  });

  final String? itemId;
  final ValueChanged<String> onNavigate;
  final Widget child;

  static const Map<ShortcutActivator, Intent> _shortcuts = {
    AppShortcuts.editItem: _DetailIntent(_DetailCommand.edit),
    AppShortcuts.duplicateItem: _DetailIntent(_DetailCommand.duplicate),
    AppShortcuts.previousItem: _DetailIntent(_DetailCommand.previous),
    AppShortcuts.nextItem: _DetailIntent(_DetailCommand.next),
  };

  // RQ-NFR-007 / DEC-DET-008
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = itemId;
    final adjacent = id == null
        ? AdjacentItems.none
        : ref.watch(adjacentItemsProvider(id));
    final item = id == null ? null : ref.watch(itemDetailProvider(id)).value;

    String? target(_DetailCommand command) => switch (command) {
      _DetailCommand.previous => adjacent.previousId,
      _DetailCommand.next => adjacent.nextId,
      _ => null,
    };

    bool enabled(_DetailCommand command) => switch (command) {
      _DetailCommand.edit || _DetailCommand.duplicate => item != null,
      // Alt+arrows move the caret by word in text fields (macOS).
      _ => target(command) != null && !_textFieldFocused,
    };

    void run(_DetailCommand command) {
      final adjacentId = target(command);
      if (adjacentId != null) {
        onNavigate(adjacentId);
      } else if (item != null && command == _DetailCommand.edit) {
        context.push(AppRoutes.itemEditOf(item.id));
      } else if (item != null && command == _DetailCommand.duplicate) {
        duplicateItem(context, ref, item);
      }
    }

    return Shortcuts(
      shortcuts: _shortcuts,
      child: Actions(
        actions: {_DetailIntent: _DetailAction(enabled, run)},
        child: child,
      ),
    );
  }

  /// True while a text field has the focus (same rule as RQ-NFR-004).
  /// RQ-NFR-007 / DEC-DET-008
  static bool get _textFieldFocused {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused != null &&
        (focused.widget is EditableText ||
            focused.findAncestorWidgetOfExactType<EditableText>() != null);
  }
}
