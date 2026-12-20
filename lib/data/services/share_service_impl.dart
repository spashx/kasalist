// RQ-EXP-003
// Concrete share implementation using the `share_plus` package.
// Dispatches a file to the native OS share mechanism.
// Model: Claude Opus 4.6

import 'package:share_plus/share_plus.dart';

import '../../domain/services/share_service.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// RQ-EXP-003
abstract final class _ShareStrings {
  _ShareStrings._();

  // RQ-NFR-008 / DEC-NFR-026: product name KasaList.
  static const String defaultSubject = 'KasaList - Asset Inventory Export';
}

// ---------------------------------------------------------------------------
// Implementation
// ---------------------------------------------------------------------------

/// Shares files via the native OS share sheet using `share_plus` -- RQ-EXP-003.
class ShareServiceImpl implements ShareService {
  // RQ-EXP-003
  @override
  Future<void> shareFile(
    String filePath, {
    String subject = _ShareStrings.defaultSubject,
  }) async {
    await Share.shareXFiles([XFile(filePath)], subject: subject);
  }
}
