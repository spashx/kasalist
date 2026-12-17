// RQ-MED-006 / RQ-MED-001 / RQ-MED-007 / RQ-LNG-001 / DEC-MED-007
// Runs a media import in the item form and reports a failure in a SnackBar.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';

import '../../../domain/services/media_store.dart';
import '../../common/l10n_extension.dart';

/// Runs [action]; when it throws, shows a localized SnackBar instead of
/// letting the error escape -- RQ-MED-006. A rejected undecodable photo gets
/// its own message -- RQ-MED-007.
Future<void> guardImport(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    await action();
  } on UnsupportedPhotoException {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.itemFormPhotoUnsupported)));
  } on Object catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.itemFormImportFailed('$e'))));
  }
}
