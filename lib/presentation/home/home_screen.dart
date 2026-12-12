// RQ-SCR-001 / RQ-OBJ-005 / RQ-OBJ-007 / RQ-SCR-003 / RQ-SCR-004 / RQ-SET-001
// RQ-SEL-001 / RQ-SEL-002 / RQ-SEL-003 / RQ-OBJ-010 / RQ-OBJ-011
// RQ-ABT-001
// Home screen: displays the sorted item list, provides navigation to the
// item creation form, supports multi-selection with batch deletion,
// text search filtering across all item properties and tags, and an About
// dialog accessible via the AppBar (D-64).
// Model: Claude Opus 4.6

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_routes.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../data/providers/package_info_provider.dart';
import '../../data/providers/media_providers.dart';
import '../common/encrypted_media_image.dart';
import '../../domain/entities/item.dart';
import 'item_list_provider.dart';
import 'item_search_filter.dart';
import 'search_notifier.dart';
import '../export/export_notifier.dart';
import 'selection_notifier.dart';
import 'tag_list_provider.dart';
import 'widgets/delete_confirmation_dialog.dart';
import 'widgets/filter_select_sheet.dart';
import '../common/l10n_extension.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

/// Non-translatable About dialog facts (RQ-ABT-001).
abstract final class _AboutInfo {
  _AboutInfo._();

  static const String author = 'spashx';
  static const String licence = 'GPL-3.0';
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

/// Main screen: sorted item list (RQ-SCR-001 / RQ-SCR-003) with FAB to create
/// a new item (RQ-OBJ-005 / RQ-OBJ-007), multi-selection mode for batch
/// operations (RQ-SEL-001 / RQ-SEL-002 / RQ-OBJ-011), and text search bar
/// for filtering across all item properties and tags (RQ-SCR-004 / D-33).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const double _searchBarPadding = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(itemListNotifierProvider);
    final selectionState = ref.watch(selectionNotifierProvider);
    final query = ref.watch(searchNotifierProvider);
    final tagsAsync = ref.watch(tagListProvider);
    // -- D-63: pre-load package metadata so it is ready when the dialog opens.
    final packageInfo = ref.watch(packageInfoProvider).valueOrNull;

    // -- D-51: listen for export state changes and show feedback
    ref.listen<AsyncValue<String?>>(exportNotifierProvider, (prev, next) {
      if (!context.mounted) return;
      next.whenOrNull(
        data: (path) {
          if (path != null && prev is AsyncLoading) {
            // Navigate to export screen for ZIP / share actions
            context.push(AppRoutes.export);
          }
        },
        error: (err, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.homeExportFailed('$err'))),
          );
        },
      );
    });

    return Scaffold(
      appBar: selectionState.isActive
          ? _buildSelectionAppBar(context, ref, selectionState, listAsync)
          : _buildDefaultAppBar(context, packageInfo),
      body: listAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text(context.l10n.commonError('$err'))),
        data: (state) {
          // -- D-34: build tag name lookup for search filtering
          final tags = tagsAsync.valueOrNull ?? const [];
          final tagMap = {for (final t in tags) t.id: t.name.toLowerCase()};

          // -- D-34: apply search filter
          final lowerQuery = query.toLowerCase();
          final displayItems = lowerQuery.isEmpty
              ? state.items
              : state.items
                    .where((i) => itemMatchesQuery(i, lowerQuery, tagMap))
                    .toList();

          return Column(
            children: [
              // -- D-33: search bar (hidden during selection mode)
              if (!selectionState.isActive) _SearchBar(query: query),
              Expanded(
                child: displayItems.isEmpty
                    ? Center(
                        child: Text(
                          state.items.isEmpty
                              ? context.l10n.homeEmptyTitle
                              : context.l10n.homeNoResults,
                        ),
                      )
                    : ListView.builder(
                        itemCount: displayItems.length,
                        itemBuilder: (context, index) => _ItemTile(
                          item: displayItems[index],
                          isSelectionActive: selectionState.isActive,
                          isSelected: selectionState.selectedIds.contains(
                            displayItems[index].id,
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: selectionState.isActive
          ? null
          : FloatingActionButton(
              tooltip: context.l10n.homeAddItem,
              onPressed: () => context.push(AppRoutes.itemCreate),
              child: const Icon(Icons.add),
            ),
    );
  }

  // -------------------------------------------------------------------------
  // AppBar builders -- D-29
  // -------------------------------------------------------------------------

  /// Default AppBar with app title, tag management, and about icons
  /// -- D-43 / D-64.
  PreferredSizeWidget _buildDefaultAppBar(
    BuildContext context,
    PackageInfo? packageInfo,
  ) {
    return AppBar(
      title: const Text(AppConstants.appName),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.label_outline),
          tooltip: context.l10n.homeManageTags,
          onPressed: () => context.push(AppRoutes.tagManagement),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: context.l10n.homeSettings,
          onPressed: () => context.push(AppRoutes.settings),
        ),
        IconButton(
          icon: const Icon(Icons.info_outline),
          tooltip: context.l10n.homeAbout,
          onPressed: () => _showAboutDialog(context, packageInfo),
        ),
      ],
    );
  }

  /// Shows the built-in Material About dialog -- D-62 / RQ-ABT-001.
  void _showAboutDialog(BuildContext context, PackageInfo? packageInfo) {
    final version = packageInfo != null
        ? '${packageInfo.version}+${packageInfo.buildNumber}'
        : '';

    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: version,
      applicationLegalese: '${_AboutInfo.licence} -- ${_AboutInfo.author}',
      children: <Widget>[
        const SizedBox(height: AppConstants.formFieldSpacing),
        Text(context.l10n.aboutAttribution),
      ],
    );
  }

  /// Selection-mode AppBar showing count, cancel, delete, and filter -- D-29.
  PreferredSizeWidget _buildSelectionAppBar(
    BuildContext context,
    WidgetRef ref,
    SelectionState selectionState,
    AsyncValue<ItemListState> listAsync,
  ) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      leading: IconButton(
        icon: const Icon(Icons.close),
        tooltip: context.l10n.homeCancelSelection,
        onPressed: () => ref.read(selectionNotifierProvider.notifier).cancel(),
      ),
      title: Text(context.l10n.homeSelectedCount(selectionState.count)),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.ios_share_outlined),
          tooltip: context.l10n.homeExportSelected,
          onPressed: selectionState.count > 0
              ? () => ref
                    .read(exportNotifierProvider.notifier)
                    .exportPdf(selectionState.selectedIds.toList())
              : null,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: context.l10n.homeDeleteSelected,
          onPressed: () => _onDeletePressed(context, ref, selectionState),
        ),
        IconButton(
          icon: const Icon(Icons.filter_list),
          tooltip: context.l10n.homeSelectBy,
          onPressed: () {
            final items = listAsync.valueOrNull?.items ?? const [];
            showFilterSelectSheet(context: context, ref: ref, items: items);
          },
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Delete handler -- D-30
  // -------------------------------------------------------------------------

  Future<void> _onDeletePressed(
    BuildContext context,
    WidgetRef ref,
    SelectionState selectionState,
  ) async {
    final confirmed = await showDeleteConfirmationDialog(
      context,
      selectionState.count,
    );
    if (confirmed != true) return;

    final ids = selectionState.selectedIds.toList();
    // RQ-MED-005 / D-88: rows then media files.
    await ref.read(deleteItemsUseCaseProvider).call(ids);
    ref.read(selectionNotifierProvider.notifier).cancel();
  }
}

// ---------------------------------------------------------------------------
// Item tile
// ---------------------------------------------------------------------------

/// One row in the home item list -- RQ-SCR-001 / RQ-SEL-001.
///
/// In normal mode, tap navigates to edit (RQ-OBJ-009).
/// Long-press enters selection mode (RQ-SEL-001 / D-28).
/// In selection mode, tap toggles the item (D-28).
class _ItemTile extends ConsumerWidget {
  const _ItemTile({
    required this.item,
    required this.isSelectionActive,
    required this.isSelected,
  });

  final Item item;
  final bool isSelectionActive;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: isSelectionActive
          ? Checkbox(
              value: isSelected,
              onChanged: (_) => ref
                  .read(selectionNotifierProvider.notifier)
                  .toggleItem(item.id),
            )
          : _ItemThumbnail(item: item),
      title: Text(item.name),
      subtitle: Text(item.category),
      selected: isSelected,
      onTap: isSelectionActive
          ? () =>
                ref.read(selectionNotifierProvider.notifier).toggleItem(item.id)
          : () => context.push(AppRoutes.itemDetailOf(item.id)),
      onLongPress: isSelectionActive
          ? null
          : () => ref
                .read(selectionNotifierProvider.notifier)
                .enterSelectionMode(item.id),
    );
  }
}

// ---------------------------------------------------------------------------
// Search bar -- D-33
// ---------------------------------------------------------------------------

/// Always-visible search bar above the item list -- D-33 / RQ-SCR-004.
///
/// Hidden during selection mode (the parent conditionally excludes it).
class _SearchBar extends ConsumerWidget {
  const _SearchBar({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(HomeScreen._searchBarPadding),
      child: TextField(
        // Sync controller text with provider state (e.g. after clear()).
        controller: TextEditingController.fromValue(
          TextEditingValue(
            text: query,
            selection: TextSelection.collapsed(offset: query.length),
          ),
        ),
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
        ),
        onChanged: (value) =>
            ref.read(searchNotifierProvider.notifier).setQuery(value),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Item thumbnail
// ---------------------------------------------------------------------------

/// Small thumbnail showing the item's main photo (RQ-MED-001).
///
/// Falls back to a placeholder icon when no main photo is attached.
class _ItemThumbnail extends StatelessWidget {
  const _ItemThumbnail({required this.item});

  final Item item;

  static const double _size = 48.0;
  static const double _borderRadius = 4.0;

  @override
  Widget build(BuildContext context) {
    final mainPhoto = item.mainPhoto;

    if (mainPhoto == null) {
      return const SizedBox(
        width: _size,
        height: _size,
        child: Icon(Icons.image_not_supported_outlined),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(_borderRadius),
      child: MediaImage(
        storageKey: mainPhoto.storageKey,
        thumbnail: true,
        width: _size,
        height: _size,
      ),
    );
  }
}
