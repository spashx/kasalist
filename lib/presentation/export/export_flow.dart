// RQ-EXP-004 / RQ-EXP-006 / D-104
// Entry point of the export flow, shared by the selection app bar and the
// item detail view.
// Generated with Claude Code
//
// Contract stub created before the parallel work packages: WP-6 replaces the
// body with the format sheet -> progress -> result sheet flow of D-104.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'export_notifier.dart';

/// Starts the export of [itemIds] -- RQ-EXP-004 / D-104.
Future<void> startExportFlow(
  BuildContext context,
  WidgetRef ref,
  List<String> itemIds,
) async {
  await ref.read(exportNotifierProvider.notifier).exportPdf(itemIds);
}
