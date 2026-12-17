// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002 / DEC-SCR-008 / RQ-DSN-001
// Export flow shared by the selection app bar and the item detail view:
// format sheet -> progress dialog -> result sheet (share / save as / open).
// Generated with Claude Code (v2.0 changes)

import '../../core/theme/design_tokens.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../common/l10n_extension.dart';
import '../home/selection_notifier.dart';
import 'export_notifier.dart';
import 'report_texts_builder.dart';

/// Localized text of an export failure (error codes never reach the UI as
/// English text) -- RQ-LNG-001.
String _errorText(AppLocalizations l10n, ExportError error) =>
    switch (error.code) {
      ExportErrorCode.noItemsFound => l10n.exportNoItemsFound,
      ExportErrorCode.noFile => l10n.exportNoFile,
      null => l10n.exportFailed(error.details),
    };

/// Starts the export of [itemIds]: asks for the format, generates the file
/// behind a progress dialog, then offers share / save / open -- RQ-EXP-004 /
/// DEC-SCR-008. Leaves multi-selection mode after a successful generation.
Future<void> startExportFlow(
  BuildContext context,
  WidgetRef ref,
  List<String> itemIds,
) async {
  final format = await showModalBottomSheet<ExportFormat>(
    context: context,
    showDragHandle: true,
    builder: (_) => ExportFormatSheet(count: itemIds.length),
  );
  if (format == null || !context.mounted) return;

  final l10n = context.l10n;
  final texts = buildReportTexts(l10n);
  final navigator = Navigator.of(context, rootNavigator: true);
  final notifier = ref.read(exportNotifierProvider.notifier);

  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ProgressDialog(),
    ),
  );
  if (format == ExportFormat.pdf) {
    await notifier.exportPdf(itemIds, texts);
  } else {
    await notifier.exportZip(itemIds, texts);
  }
  navigator.pop();
  if (!context.mounted) return;

  final state = ref.read(exportNotifierProvider);
  if (state is ExportError) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_errorText(l10n, state))));
    notifier.reset();
    return;
  }
  if (state is! ExportReady) return;

  ref.read(selectionNotifierProvider.notifier).cancel();
  final messenger = ScaffoldMessenger.of(context);

  Future<void> guarded(
    Future<void> Function() action,
    String Function(String) failure,
  ) async {
    try {
      await action();
    } on Object catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure('$e'))));
    }
  }

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => ExportResultSheet(
      fileName: state.fileName,
      onShare: () => guarded(
        () => notifier.share(subject: l10n.exportShareSubject),
        l10n.exportFailed,
      ),
      onSaveAs: () => guarded(() async {
        final saved = await notifier.saveAs();
        if (saved != null) {
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.exportSaved(saved))),
          );
        }
      }, l10n.exportFailed),
      onOpen: () => guarded(notifier.open, l10n.exportOpenFailed),
    ),
  );
  notifier.reset();
}

/// Modal sheet asking PDF or ZIP -- RQ-EXP-004 / DEC-SCR-008.
class ExportFormatSheet extends StatelessWidget {
  const ExportFormatSheet({super.key, required this.count});

  final int count;

  // RQ-EXP-004
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              l10n.exportFormatTitle(count),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(l10n.exportFormatPdf),
            subtitle: Text(l10n.exportFormatPdfDescription),
            onTap: () => Navigator.of(context).pop(ExportFormat.pdf),
          ),
          ListTile(
            leading: const Icon(Icons.folder_zip_outlined),
            title: Text(l10n.exportFormatZip),
            subtitle: Text(l10n.exportFormatZipDescription),
            onTap: () => Navigator.of(context).pop(ExportFormat.zip),
          ),
        ],
      ),
    );
  }
}

/// Modal sheet shown once the file is ready -- RQ-EXP-004 / RQ-EXP-006.
class ExportResultSheet extends StatelessWidget {
  const ExportResultSheet({
    super.key,
    required this.fileName,
    required this.onShare,
    required this.onSaveAs,
    required this.onOpen,
  });

  final String fileName;
  final VoidCallback onShare;
  final VoidCallback onSaveAs;
  final VoidCallback onOpen;

  // RQ-EXP-004 / RQ-EXP-006
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              l10n.exportReadyTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(fileName),
          ),
          ListTile(
            leading: const Icon(Icons.ios_share_outlined),
            title: Text(l10n.exportShare),
            onTap: onShare,
          ),
          ListTile(
            leading: const Icon(Icons.save_alt_outlined),
            title: Text(l10n.exportSaveAs),
            onTap: onSaveAs,
          ),
          ListTile(
            leading: const Icon(Icons.open_in_new),
            title: Text(l10n.exportOpen),
            onTap: onOpen,
          ),
        ],
      ),
    );
  }
}

/// Non-dismissible "generating" dialog -- DEC-SCR-008.
/// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
class _ProgressDialog extends StatelessWidget {
  const _ProgressDialog();

  static const double _gap = SemanticTokens.spaceLoose;

  // RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: _gap),
            Flexible(child: Text(context.l10n.exportGenerating)),
          ],
        ),
      ),
    );
  }
}
