// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / DEC-EXP-003 / DEC-EXP-013
// Riverpod providers for export services.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/services/pdf_export_service.dart';
import '../../domain/services/save_location_service.dart';
import '../../domain/services/share_service.dart';
import '../../domain/services/zip_export_service.dart';
import '../../domain/services/document_opener.dart';
import '../services/document_opener_impl.dart';
import '../services/pdf_export_service_impl.dart';
import '../services/save_location_service_impl.dart';
import '../services/share_service_impl.dart';
import '../services/zip_export_service_impl.dart';
import 'media_providers.dart';

part 'export_providers.g.dart';

/// Loads the embedded Roboto fonts -- RQ-EXP-008 / DEC-EXP-013.
Future<PdfFontData> _loadReportFonts() async => PdfFontData(
  regular: await rootBundle.load(_ReportFontAssets.regular),
  bold: await rootBundle.load(_ReportFontAssets.bold),
);

// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004
abstract final class _ReportFontAssets {
  _ReportFontAssets._();

  static const String regular = 'assets/fonts/Roboto-Regular.ttf';
  static const String bold = 'assets/fonts/Roboto-Bold.ttf';
}

/// Provides the singleton [PdfExportService] backed by [PdfExportServiceImpl]
/// -- DEC-EXP-003 / RQ-EXP-001.
@Riverpod(keepAlive: true)
PdfExportService pdfExportService(PdfExportServiceRef ref) {
  return PdfExportServiceImpl(
    ref.watch(mediaStoreProvider),
    fontLoader: _loadReportFonts,
  );
}

/// Provides the singleton [ZipExportService] backed by [ZipExportServiceImpl]
/// -- RQ-EXP-002.
@Riverpod(keepAlive: true)
ZipExportService zipExportService(ZipExportServiceRef ref) {
  return ZipExportServiceImpl(ref.watch(mediaStoreProvider));
}

/// Provides the singleton [SaveLocationService] backed by
/// [SaveLocationServiceImpl] -- DEC-EXP-011 / RQ-EXP-002.
@Riverpod(keepAlive: true)
SaveLocationService saveLocationService(SaveLocationServiceRef ref) {
  return SaveLocationServiceImpl();
}

/// Provides the singleton [ShareService] backed by [ShareServiceImpl]
/// -- RQ-EXP-003.
@Riverpod(keepAlive: true)
ShareService shareService(ShareServiceRef ref) {
  return ShareServiceImpl();
}

/// Opens files with the OS default application -- RQ-DET-003 / DEC-NFR-021.
@Riverpod(keepAlive: true)
DocumentOpener documentOpener(Ref ref) => DocumentOpenerImpl();
