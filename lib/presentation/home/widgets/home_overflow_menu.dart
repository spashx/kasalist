// RQ-ABT-001 / RQ-SET-001 / RQ-TAG-001 / DEC-ABT-001 / DEC-ABT-003
// Overflow menu of the home app bar: Tags, Settings, About.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../data/providers/package_info_provider.dart';
import '../../common/l10n_extension.dart';

/// Non-translatable About dialog facts (RQ-ABT-001).
abstract final class _AboutInfo {
  _AboutInfo._();

  static const String author = 'spashx';
  static const String licence = 'GPL-3.0';
}

// RQ-ABT-001 / RQ-SET-001 / RQ-TAG-001
enum _Entry { tags, settings, about }

/// Overflow menu with Tags, Settings and About entries.
/// RQ-ABT-001 / RQ-SET-001 / RQ-TAG-001
class HomeOverflowMenu extends ConsumerWidget {
  const HomeOverflowMenu({super.key});

  // RQ-ABT-001 / RQ-SET-001 / RQ-TAG-001
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // DEC-ABT-002: pre-load package metadata so it is ready when the dialog opens.
    final packageInfo = ref.watch(packageInfoProvider).valueOrNull;
    return PopupMenuButton<_Entry>(
      onSelected: (entry) {
        switch (entry) {
          case _Entry.tags:
            context.push(AppRoutes.tagManagement);
          case _Entry.settings:
            context.push(AppRoutes.settings);
          case _Entry.about:
            final version = packageInfo != null
                ? '${packageInfo.version}+${packageInfo.buildNumber}'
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
