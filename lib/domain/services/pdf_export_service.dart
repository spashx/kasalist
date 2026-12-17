// RQ-EXP-001 / RQ-EXP-007 / DEC-EXP-002 / DEC-EXP-014
// Domain-level interface for PDF report generation.
// Pure Dart -- no dependency on Flutter, pdf package, or any infrastructure.
// Generated with Claude Code (v2.0 changes)

import 'pdf_report_request.dart';

/// Contract for generating a PDF export report -- RQ-EXP-001 / DEC-EXP-002.
///
/// The concrete implementation lives in lib/data/services/.
abstract interface class PdfExportService {
  /// Generates the insurance report described by [request] in the temporary
  /// export directory and returns the absolute path of the PDF -- DEC-EXP-014.
  /// RQ-EXP-001
  Future<String> exportToPdf(PdfReportRequest request);
}
