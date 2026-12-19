// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-010 / RQ-EXP-011 / DEC-EXP-003 / DEC-EXP-017 / DEC-EXP-020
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
import '../recognition/pdf_page_rasteriser.dart';
import '../services/document_opener_impl.dart';
import '../services/pdf_export_service_impl.dart';
import '../services/save_location_service_impl.dart';
import '../services/share_service_impl.dart';
import '../services/zip_export_service_impl.dart';
import 'media_providers.dart';

part 'export_providers.g.dart';

/// Loads the embedded Manrope fonts and their Roboto fallback
/// -- RQ-EXP-008 / RQ-EXP-010 / DEC-EXP-017.
Future<PdfFontData> _loadReportFonts() async => PdfFontData(
  regular: await rootBundle.load(_ReportFontAssets.regular),
  bold: await rootBundle.load(_ReportFontAssets.bold),
  heading: await rootBundle.load(_ReportFontAssets.heading),
  fallbackRegular: await rootBundle.load(_ReportFontAssets.fallbackRegular),
  fallbackBold: await rootBundle.load(_ReportFontAssets.fallbackBold),
);

// RQ-EXP-008 / RQ-EXP-010 / DEC-EXP-017
abstract final class _ReportFontAssets {
  _ReportFontAssets._();

  static const String regular = 'assets/fonts/Manrope-400.ttf';
  static const String bold = 'assets/fonts/Manrope-700.ttf';
  static const String heading = 'assets/fonts/Manrope-800.ttf';
  static const String fallbackRegular = 'assets/fonts/Roboto-Regular.ttf';
  static const String fallbackBold = 'assets/fonts/Roboto-Bold.ttf';
}

/// Provides the singleton [PdfExportService] backed by [PdfExportServiceImpl]
/// -- DEC-EXP-003 / RQ-EXP-001; invoices are rasterised by pdfx
/// (RQ-EXP-011 / DEC-EXP-020).
@Riverpod(keepAlive: true)
PdfExportService pdfExportService(PdfExportServiceRef ref) {
  return PdfExportServiceImpl(
    ref.watch(mediaStoreProvider),
    rasteriser: PdfxPageRasteriser(),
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
