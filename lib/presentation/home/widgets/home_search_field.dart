// RQ-SCR-004 / RQ-NFR-004 / DEC-SCR-002 / RQ-DSN-001 / RQ-SCR-014 / DEC-SCR-017
// Search field owning its controller (fixes the v1 per-build controller),
// followed by the saved searches button.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../common/l10n_extension.dart';
import '../search_notifier.dart';
import 'saved_searches_sheet.dart';

/// Search field bound to [SearchNotifier]; [focusNode] lets Ctrl+F focus it.
/// RQ-SCR-004 / RQ-NFR-004
class HomeSearchField extends ConsumerStatefulWidget {
  const HomeSearchField({super.key, required this.focusNode});

  final FocusNode focusNode;

  // RQ-SCR-004 / RQ-NFR-004
  @override
  ConsumerState<HomeSearchField> createState() => _HomeSearchFieldState();
}

// RQ-SCR-004 / RQ-NFR-004
class _HomeSearchFieldState extends ConsumerState<HomeSearchField> {
  static const double _padding = SemanticTokens.spaceSmall;

  late final TextEditingController _controller = TextEditingController(
    text: ref.read(searchNotifierProvider),
  );

  // RQ-SCR-004 / RQ-NFR-004
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // RQ-SCR-004 / RQ-NFR-004
  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchNotifierProvider);
    // Sync when the query is changed elsewhere (e.g. "clear filters").
    if (_controller.text != query) {
      _controller.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        _padding,
        _padding,
        _padding,
        SemanticTokens.spaceNone,
      ),
      child: Row(
        children: [
          Expanded(child: _field(context, query)),
          // RQ-SCR-014 / DEC-SCR-017
          IconButton(
            icon: const Icon(Icons.bookmarks_outlined),
            tooltip: context.l10n.savedSearchesTitle,
            onPressed: () => showSavedSearchesSheet(context, ref),
          ),
        ],
      ),
    );
  }

  /// The search text field -- RQ-SCR-004 / RQ-NFR-004.
  Widget _field(BuildContext context, String query) => TextField(
    controller: _controller,
    focusNode: widget.focusNode,
    decoration: InputDecoration(
      prefixIcon: const Icon(Icons.search),
      hintText: context.l10n.homeSearchHint,
      suffixIcon: query.isNotEmpty
          ? IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () =>
                  ref.read(searchNotifierProvider.notifier).clear(),
            )
          : null,
      border: const OutlineInputBorder(),
      isDense: true,
    ),
    onChanged: (value) =>
        ref.read(searchNotifierProvider.notifier).setQuery(value),
  );
}
