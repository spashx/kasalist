// RQ-SCR-014 / DEC-SCR-015 / DEC-SCR-017 / RQ-DSN-001
// Bottom sheet saving the current view under a name, listing, applying and
// deleting the saved searches.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../common/l10n_extension.dart';
import '../inventory_filters_notifier.dart';
import '../saved_search_controller.dart';
import '../search_notifier.dart';

/// Shows the saved searches sheet; [ref] belongs to the caller, which
/// outlives the sheet for the save dialog -- RQ-SCR-014 / DEC-SCR-017.
Future<void> showSavedSearchesSheet(BuildContext context, WidgetRef ref) =>
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => _SavedSearchesSheet(
        onSaveCurrent: () => _saveCurrentView(context, ref),
        callerRef: ref,
      ),
    );

/// Asks a name then saves the current view under it -- RQ-SCR-014 /
/// DEC-SCR-015.
Future<void> _saveCurrentView(BuildContext context, WidgetRef ref) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => const _NameDialog(),
  );
  if (name == null) return;
  await ref.read(savedSearchControllerProvider.notifier).save(name);
}

// RQ-SCR-014 / DEC-SCR-017
class _SavedSearchesSheet extends ConsumerWidget {
  const _SavedSearchesSheet({
    required this.onSaveCurrent,
    required this.callerRef,
  });

  final VoidCallback onSaveCurrent;

  /// Caller's ref used for the intents, valid after the sheet closes.
  final WidgetRef callerRef;

  static const double _padding = SemanticTokens.spaceDefault;

  // RQ-SCR-014 / DEC-SCR-017
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final searches = ref.watch(savedSearchesProvider);
    final canSave =
        ref.watch(searchNotifierProvider).trim().isNotEmpty ||
        ref.watch(inventoryFiltersNotifierProvider).isActive;
    final controller = callerRef.read(savedSearchControllerProvider.notifier);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(_padding),
            child: Text(
              l10n.savedSearchesTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_add_outlined),
            title: Text(l10n.savedSearchesSaveCurrent),
            enabled: canSave,
            onTap: () {
              Navigator.of(context).pop();
              onSaveCurrent();
            },
          ),
          const Divider(height: SemanticTokens.strokeHairline),
          if (searches.isEmpty)
            Padding(
              padding: const EdgeInsets.all(_padding),
              child: Text(l10n.savedSearchesEmpty),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final search in searches)
                    ListTile(
                      leading: const Icon(Icons.bookmark_outline),
                      title: Text(search.name),
                      onTap: () {
                        controller.apply(search);
                        Navigator.of(context).pop();
                      },
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: l10n.savedSearchesDelete,
                        onPressed: () => controller.delete(search.name),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Dialog asking the saved search name; Save is disabled for a blank name
/// -- RQ-SCR-014 / DEC-SCR-015.
class _NameDialog extends StatefulWidget {
  const _NameDialog();

  // RQ-SCR-014 / DEC-SCR-015
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

// RQ-SCR-014 / DEC-SCR-015
class _NameDialogState extends State<_NameDialog> {
  final TextEditingController _controller = TextEditingController();

  // RQ-SCR-014
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // RQ-SCR-014 / DEC-SCR-015
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = _controller.text.trim();
    void submit() => Navigator.of(context).pop(name);
    return AlertDialog(
      title: Text(l10n.savedSearchesSaveTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.savedSearchesNameLabel),
        onChanged: (_) => setState(() {}),
        onSubmitted: name.isEmpty ? null : (_) => submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: name.isEmpty ? null : submit,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
