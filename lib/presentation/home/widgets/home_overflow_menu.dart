// RQ-ABT-001 / RQ-SET-001 / RQ-TAG-001 / DEC-ABT-001 / DEC-ABT-003 / RQ-EXP-009 / DEC-SCR-018
// RQ-INV-001 / DEC-INV-005 / RQ-NFR-009 (TASK-NFR-017)
// Overflow menu of the home app bar: Export displayed items, Inventory a room,
// Tags, Settings, About.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/build_info.dart';
import '../../../core/router/app_routes.dart';
import '../../../data/providers/package_info_provider.dart';
import '../../common/l10n_extension.dart';
import '../../export/export_flow.dart';
import '../displayed_items_provider.dart';
import 'room_inventory_start.dart';

/// Non-translatable About dialog facts (RQ-ABT-001).
abstract final class _AboutInfo {
  _AboutInfo._();

  static const String author = 'spashx';
  static const String licence = 'GPL-3.0';
}

// RQ-ABT-001 / RQ-SET-001 / RQ-TAG-001 / RQ-EXP-009 / RQ-INV-001
enum _Entry { exportDisplayed, roomInventory, tags, settings, about }

/// Overflow menu with Export displayed items, Inventory a room, Tags,
/// Settings and About entries.
/// RQ-ABT-001 / RQ-SET-001 / RQ-TAG-001 / RQ-EXP-009 / RQ-INV-001 / DEC-INV-005
class HomeOverflowMenu extends ConsumerWidget {
  const HomeOverflowMenu({super.key});

  // RQ-ABT-001 / RQ-SET-001 / RQ-TAG-001 / RQ-EXP-009
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // RQ-EXP-009 / DEC-SCR-018: search, filters and pending deletions applied.
    final displayed = ref.watch(displayedItemsProvider).valueOrNull ?? const [];
    // DEC-ABT-002: pre-load package metadata so it is ready when the dialog opens.
    final packageInfo = ref.watch(packageInfoProvider).valueOrNull;
    return PopupMenuButton<_Entry>(
      onSelected: (entry) {
        switch (entry) {
          case _Entry.exportDisplayed:
            startExportFlow(context, ref, [for (final i in displayed) i.id]);
          case _Entry.roomInventory:
            startRoomInventory(context, ref);
          case _Entry.tags:
            context.push(AppRoutes.tagManagement);
          case _Entry.settings:
            context.push(AppRoutes.settings);
          case _Entry.about:
            // RQ-NFR-009: version followed by the build commit.
            final version = packageInfo != null
                ? BuildInfo.versionLabel(
                    packageInfo.version,
                    packageInfo.buildNumber,
                  )
                : '';
            showAboutDialog(
              context: context,
              applicationName: AppConstants.appName,
              applicationVersion: version,
              applicationLegalese:
                  '${_AboutInfo.licence} -- ${_AboutInfo.author}',
              children: <Widget>[
                const SizedBox(height: AppConstants.formFieldSpacing),
                Text(l10n.aboutAttribution),
              ],
            );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _Entry.exportDisplayed,
          enabled: displayed.isNotEmpty,
          child: ListTile(
            leading: const Icon(Icons.ios_share_outlined),
            title: Text(l10n.homeExportDisplayed),
            enabled: displayed.isNotEmpty,
          ),
        ),
        // RQ-INV-001 / DEC-INV-005
        PopupMenuItem(
          value: _Entry.roomInventory,
          child: ListTile(
            leading: const Icon(Icons.playlist_add),
            title: Text(l10n.roomInventoryMenu),
          ),
        ),
        PopupMenuItem(
          value: _Entry.tags,
          child: ListTile(
            leading: const Icon(Icons.label_outline),
            title: Text(l10n.homeManageTags),
          ),
        ),
        PopupMenuItem(
          value: _Entry.settings,
          child: ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.homeSettings),
          ),
        ),
        PopupMenuItem(
          value: _Entry.about,
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.homeAbout),
          ),
        ),
      ],
    );
  }
}
