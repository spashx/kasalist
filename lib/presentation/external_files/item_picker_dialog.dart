// RQ-MED-013 / DEC-MED-015 / RQ-DSN-001 / ADR-DSN-001
// Dialog choosing the existing item that receives shared files, with search.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../domain/entities/item.dart';
import '../common/l10n_extension.dart';
import '../home/item_search_filter.dart';

/// Shows [items] sorted by name with a search field; returns the id of the
/// chosen item, or null when cancelled -- RQ-MED-013 / DEC-MED-015.
Future<String?> showItemPickerDialog(BuildContext context, List<Item> items) {
  return showDialog<String>(
    context: context,
    builder: (_) => _ItemPickerDialog(items: items),
  );
}

// RQ-MED-013 / DEC-MED-015
class _ItemPickerDialog extends StatefulWidget {
  const _ItemPickerDialog({required this.items});

  final List<Item> items;

  // RQ-MED-013
  @override
  State<_ItemPickerDialog> createState() => _ItemPickerDialogState();
}

// RQ-MED-013 / DEC-MED-015
class _ItemPickerDialogState extends State<_ItemPickerDialog> {
  static const double _width = SemanticTokens.layoutTextMaxWidth;
  static const double _height = SemanticTokens.mediaPreviewMaxHeight;
  static const double _gap = SemanticTokens.spaceSmall;

  /// Tag names are not searched here: only the item fields -- RQ-MED-013.
  static const Map<String, String> _noTagNames = {};

  String _query = '';

  // RQ-MED-013
  List<Item> get _matches {
    final lower = _query.trim().toLowerCase();
    return widget.items
        .where((i) => itemMatchesQuery(i, lower, _noTagNames))
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  // RQ-MED-013 / RQ-DSN-001
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final matches = _matches;
    return AlertDialog(
      title: Text(l10n.sharedFilesPickItemTitle),
      content: SizedBox(
        width: _width,
        height: _height,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.sharedFilesSearchHint,
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: _gap),
            Expanded(
              child: matches.isEmpty
                  ? Center(child: Text(l10n.sharedFilesNoItem))
                  : ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, i) => ListTile(
                        title: Text(matches[i].name),
                        subtitle: Text(matches[i].category),
                        onTap: () => Navigator.of(context).pop(matches[i].id),
                      ),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
      ],
    );
  }
}
