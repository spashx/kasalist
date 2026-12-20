// RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009 / RQ-DSN-001 / RQ-DET-006
// RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-OBJ-005 / RQ-BCK-004
// RQ-ABT-001 / DEC-SCR-005 / DEC-SCR-006 / DEC-SCR-007 / DEC-SCR-011
// RQ-DET-007 / RQ-NFR-007 / DEC-DET-005 / DEC-DET-008
// RQ-OBJ-022 / DEC-OBJ-012: reports a failed deferred deletion (TASK-NFR-015).
// Home screen v2: adaptive master-detail, sort, filters, summary, list/grid,
// selection, backup reminder and keyboard shortcuts, composed of small widgets.
// Generated with Claude Code (v2.0 changes)

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/constants/app_breakpoints.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_shortcuts.dart';
import '../../core/router/app_routes.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../common/l10n_extension.dart';
import '../item_detail/item_detail_pane.dart';
import '../item_detail/item_detail_shortcuts.dart';
import 'displayed_items_provider.dart';
import 'inventory_filters_notifier.dart';
import 'item_list_provider.dart';
import 'pending_deletion_notifier.dart';
import 'search_notifier.dart';
import 'selected_item_provider.dart';
import 'selection_notifier.dart';
import 'widgets/backup_reminder_card.dart';
import 'widgets/empty_inventory_view.dart';
import 'widgets/filter_chips_bar.dart';
import 'widgets/home_overflow_menu.dart';
import 'widgets/home_search_field.dart';
import 'dossier/dossier_header.dart';
import 'dossier/dossier_providers.dart';
import 'widgets/inventory_summary_header.dart';
import 'widgets/item_collection_view.dart';
import 'widgets/layout_toggle_button.dart';
import 'widgets/selection_actions.dart';
import 'widgets/selection_app_bar.dart';
import 'widgets/sort_menu_button.dart';

/// Main screen -- RQ-SCR-001 and the v2.0 amendments (ADR-SCR-002).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  // RQ-SCR-001
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

// RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007
// RQ-SCR-008 / RQ-SCR-009 / RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004
// RQ-OBJ-005 / RQ-BCK-004 / RQ-ABT-001
class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const int _listFlex = 2;
  static const int _detailFlex = 3;

  final FocusNode _searchFocus = FocusNode();
  StreamSubscription<int>? _deletionFailures;

  // RQ-OBJ-022 / DEC-OBJ-012
  @override
  void initState() {
    super.initState();
    _deletionFailures = ref
        .read(pendingDeletionNotifierProvider.notifier)
        .failures
        .listen(_showDeletionFailure);
  }

  // RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007
  // RQ-SCR-008 / RQ-SCR-009 / RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004
  // RQ-OBJ-005 / RQ-BCK-004 / RQ-ABT-001 / RQ-OBJ-022
  @override
  void dispose() {
    unawaited(_deletionFailures?.cancel());
    _searchFocus.dispose();
    super.dispose();
  }

  /// Tells the user that [count] items could not be deleted; they are shown
  /// again by the item list -- RQ-OBJ-022 / DEC-OBJ-012.
  void _showDeletionFailure(int count) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.itemsDeletionFailed(count))),
      );
  }

  /// True while a text field has the focus: Delete / Escape then belong to
  /// the field and must not act on the selection (RQ-NFR-004).
  bool get _textFieldFocused {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused != null &&
        (focused.widget is EditableText ||
            focused.findAncestorWidgetOfExactType<EditableText>() != null);
  }

  // RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007
  // RQ-SCR-008 / RQ-SCR-009 / RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004
  // RQ-OBJ-005 / RQ-BCK-004 / RQ-ABT-001
  void _createItem() => context.push(AppRoutes.itemCreate);

  // RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007
  // RQ-SCR-008 / RQ-SCR-009 / RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004
  // RQ-OBJ-005 / RQ-BCK-004 / RQ-ABT-001
  /// Shows the adjacent item [id] in the wide detail pane -- RQ-DET-007 / DEC-DET-005.
  void _showItem(String id) =>
      ref.read(selectedItemIdProvider.notifier).select(id);

  // RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007
  // RQ-SCR-008 / RQ-SCR-009 / RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004
  // RQ-OBJ-005 / RQ-BCK-004 / RQ-ABT-001
  void _clearFiltersAndSearch() {
    ref.read(inventoryFiltersNotifierProvider.notifier).clear();
    ref.read(searchNotifierProvider.notifier).clear();
  }

  // RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007
  // RQ-SCR-008 / RQ-SCR-009 / RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004
  // RQ-OBJ-005 / RQ-BCK-004 / RQ-ABT-001
  @override
  Widget build(BuildContext context) {
    final selection = ref.watch(selectionNotifierProvider);
    final layout =
        ref.watch(appSettingsProvider).valueOrNull?.listLayout ??
        ListLayout.list;
    // RQ-NFR-007 / DEC-DET-008: detail shortcuts act on the wide pane only.
    final paneItemId =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.masterDetail
        ? ref.watch(selectedItemIdProvider)
        : null;

    return CallbackShortcuts(
      bindings: {
        AppShortcuts.newItem: _createItem,
        AppShortcuts.search: _searchFocus.requestFocus,
        AppShortcuts.cancelSelection: () {
          if (selection.isActive && !_textFieldFocused) {
            ref.read(selectionNotifierProvider.notifier).cancel();
          }
        },
        AppShortcuts.deleteSelection: () {
          if (selection.isActive && !_textFieldFocused) {
            deleteSelectedItems(context, ref);
          }
        },
      },
      child: ItemDetailShortcuts(
        itemId: paneItemId,
        onNavigate: _showItem,
        child: Focus(
          autofocus: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= AppBreakpoints.masterDetail;
              return Scaffold(
                appBar: selection.isActive
                    ? const SelectionAppBar()
                    : AppBar(
                        title: const Text(AppConstants.appName),
                        actions: [
                          const SortMenuButton(),
                          LayoutToggleButton(layout: layout),
                          const HomeOverflowMenu(),
                        ],
                      ),
                body: wide
                    ? Row(
                        children: [
                          Expanded(
                            flex: _listFlex,
                            child: _listPane(layout, true),
                          ),
                          const VerticalDivider(
                            width: SemanticTokens.strokeHairline,
                          ),
                          Expanded(flex: _detailFlex, child: _detailPane()),
                        ],
                      )
                    : _listPane(layout, false),
                floatingActionButton: selection.isActive
                    ? null
                    : wide
                    ? FloatingActionButton(
                        tooltip: context.l10n.homeAddItem,
                        onPressed: _createItem,
                        child: const Icon(Icons.add),
                      )
                    : FloatingActionButton.extended(
                        onPressed: _createItem,
                        icon: const Icon(Icons.add),
                        label: Text(context.l10n.homeAddItem),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  // RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007
  // RQ-SCR-008 / RQ-SCR-009 / RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004
  // RQ-OBJ-005 / RQ-BCK-004 / RQ-ABT-001
  Widget _detailPane() {
    final id = ref.watch(selectedItemIdProvider);
    if (id == null) {
      return Center(child: Text(context.l10n.detailSelectPrompt));
    }
    return ItemDetailPane(
      key: ValueKey(id),
      itemId: id,
      showActions: true,
      onDeleted: () => ref.read(selectedItemIdProvider.notifier).clear(),
      // RQ-DET-007 / DEC-DET-005: adjacent items replace the pane content.
      onNavigate: _showItem,
    );
  }

  // RQ-DOS-002 / RQ-SCR-011 / RQ-SCR-001 / RQ-SCR-002 / RQ-SCR-006 / RQ-SCR-007
  // RQ-SCR-008 / RQ-SCR-009 / RQ-SEL-001 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004
  // RQ-OBJ-005 / RQ-BCK-004 / RQ-ABT-001
  Widget _listPane(ListLayout layout, bool wide) {
    final all = ref.watch(itemListNotifierProvider);
    final displayed = ref.watch(displayedItemsProvider);
    final currentId = wide ? ref.watch(selectedItemIdProvider) : null;
    final inventoryEmpty = all.valueOrNull?.items.isEmpty ?? false;
    final dashboardVisible = ref.watch(dashboardVisibleProvider);

    final Widget content = all.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(context.l10n.commonError('$err'))),
      data: (state) {
        final items = displayed.valueOrNull ?? const [];
        if (state.items.isEmpty) {
          return EmptyInventoryView(onCreate: _createItem);
        }
        if (items.isEmpty) {
          return NoResultsView(onClear: _clearFiltersAndSearch);
        }
        // RQ-NFR-003 / RQ-DET-006: wide = side pane, narrow = separate screen.
        void open(String id) => wide
            ? ref.read(selectedItemIdProvider.notifier).select(id)
            : context.push(AppRoutes.itemDetailOf(id));
        return ItemCollectionView(
          items: items,
          layout: layout,
          currentId: currentId,
          onOpen: open,
          // RQ-DOS-002 / DEC-DOS-002: dossier dashboard above the collection.
          header: dashboardVisible ? DossierHeader(onOpenItem: open) : null,
        );
      },
    );

    return Column(
      children: [
        const BackupReminderCard(),
        // RQ-SCR-009: search, filters and totals are meaningless while the
        // inventory is empty (UI review of the v2 captures).
        if (!inventoryEmpty) ...[
          HomeSearchField(focusNode: _searchFocus),
          const FilterChipsBar(),
          // The dossier dashboard shows the totals while it is visible.
          if (!dashboardVisible) const InventorySummaryHeader(),
        ],
        Expanded(child: content),
      ],
    );
  }
}
