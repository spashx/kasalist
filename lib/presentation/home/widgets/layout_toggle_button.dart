// RQ-SCR-008
// App bar button switching between list and grid; choice persisted.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/repository_providers.dart';
import '../../../domain/entities/app_settings.dart';
import '../../common/l10n_extension.dart';

/// Toggles [AppSettings.listLayout] -- RQ-SCR-008.
class LayoutToggleButton extends ConsumerWidget {
  const LayoutToggleButton({super.key, required this.layout});

  final ListLayout layout;

  // RQ-SCR-008
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isList = layout == ListLayout.list;
    return IconButton(
      icon: Icon(isList ? Icons.grid_view : Icons.view_list),
      tooltip: isList ? l10n.homeLayoutGrid : l10n.homeLayoutList,
      onPressed: () async {
        final repo = ref.read(settingsRepositoryProvider);
        final current = await repo.load();
        await repo.save(
          current.copyWith(
            listLayout: isList ? ListLayout.grid : ListLayout.list,
          ),
        );
      },
    );
  }
}
