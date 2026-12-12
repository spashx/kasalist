// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / D-52
// Export screen showing progress, result, and post-export actions.
// ZIP (RQ-EXP-002) and Share (RQ-EXP-003) actions become available after
// a successful PDF export.
// Model: Claude Opus 4.6

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../home/selection_notifier.dart';
import 'export_notifier.dart';
import '../common/l10n_extension.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

abstract final class _Layout {
  _Layout._();

  static const double screenPadding = 24.0;
  static const double verticalSpacing = 16.0;
  static const double buttonSpacing = 12.0;
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

/// Export screen showing current export status and post-export actions -- D-52.
///
/// After a successful PDF export (RQ-EXP-001), the user can:
/// - Export as ZIP archive including all media (RQ-EXP-002).
/// - Share the exported file via native OS share (RQ-EXP-003).
class ExportScreen extends ConsumerWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exportState = ref.watch(exportNotifierProvider);
    final selectionState = ref.watch(selectionNotifierProvider);
    final selectedIds = selectionState.selectedIds.toList();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.detailExport)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(_Layout.screenPadding),
          child: exportState.when(
            loading: () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: _Layout.verticalSpacing),
                Text(context.l10n.exportGenerating),
              ],
            ),
            error: (err, _) => Text(
              context.l10n.exportFailed('$err'),
              textAlign: TextAlign.center,
            ),
            data: (filePath) => filePath == null
                ? Text(context.l10n.exportGenerating)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.exportSaved(filePath),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: _Layout.verticalSpacing),
                      _ActionButtons(
                        filePath: filePath,
                        selectedIds: selectedIds,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Action buttons -- RQ-EXP-002 / RQ-EXP-003
// ---------------------------------------------------------------------------

class _ActionButtons extends ConsumerWidget {
  const _ActionButtons({required this.filePath, required this.selectedIds});

  final String filePath;
  final List<String> selectedIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // -- RQ-EXP-002: Export ZIP
        Tooltip(
          message: context.l10n.exportFormatZipDescription,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.archive_outlined),
            label: Text(context.l10n.exportFormatZip),
            onPressed: () => ref
                .read(exportNotifierProvider.notifier)
                .exportZip(selectedIds),
          ),
        ),
        const SizedBox(width: _Layout.buttonSpacing),
        // -- RQ-EXP-003: Share
        Tooltip(
          message: context.l10n.exportShare,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.share_outlined),
            label: Text(context.l10n.exportShare),
            onPressed: () =>
                ref.read(exportNotifierProvider.notifier).shareFile(),
          ),
        ),
      ],
    );
  }
}
