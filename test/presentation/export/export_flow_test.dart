// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002 / DEC-SCR-008
// Widget tests for the export flow sheets and the end-to-end flow.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/export_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/services/document_opener.dart';
import 'package:flutins/domain/services/pdf_export_service.dart';
import 'package:flutins/domain/services/pdf_report_request.dart';
import 'package:flutins/domain/services/save_location_service.dart';
import 'package:flutins/domain/services/share_service.dart';
import 'package:flutins/domain/services/zip_export_service.dart';
import 'package:flutins/presentation/export/export_flow.dart';
import 'package:flutins/presentation/export/export_notifier.dart';
import 'package:flutins/presentation/home/selection_notifier.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

const _itemId = 'item-1';
// RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
const _pdfPath = '/tmp/fake/kasalist_report_2026-12-12_090507.pdf';
const _savedPath = '/user/chosen/report.pdf';
const _startLabel = 'start';

// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
class _Pdf implements PdfExportService {
  // RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
  @override
  Future<String> exportToPdf(PdfReportRequest request) async => _pdfPath;
}

// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
class _Zip implements ZipExportService {
  // RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
  @override
  Future<String> exportToZip(String pdfPath, List<Item> items) async =>
      '/tmp/fake/kasalist_export_x.zip';
}

// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
class _Share implements ShareService {
  int calls = 0;

  // RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
  @override
  Future<void> shareFile(String filePath, {String subject = ''}) async =>
      calls++;
}

// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
class _Save implements SaveLocationService {
  // RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
  @override
  Future<String?> saveCopy(
    String sourcePath, {
    required String suggestedName,
  }) async => _savedPath;
}

// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
class _Opener implements DocumentOpener {
  bool fail = false;

  // RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
  @override
  Future<void> open(String filePath) async {
    if (fail) throw const DocumentOpenException('no app');
  }
}

// RQ-EXP-004 / RQ-EXP-006 / RQ-SEL-002
void main() {
  group('ExportFormatSheet / ExportResultSheet -- RQ-EXP-004', () {
    testWidgets('Given 3 items, When the format sheet is shown, Then the '
        'title, PDF and ZIP choices are displayed', (tester) async {
      await tester.pumpWidget(
        localizedApp(const Scaffold(body: ExportFormatSheet(count: 3))),
      );

      expect(find.text('Export 3 items'), findsOneWidget);
      expect(find.text('PDF report'), findsOneWidget);
      expect(find.text('ZIP archive'), findsOneWidget);
    });

    testWidgets('Given the format sheet, When ZIP is tapped, Then the sheet '
        'pops with ExportFormat.zip', (tester) async {
      ExportFormat? result;
      await tester.pumpWidget(
        localizedApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showModalBottomSheet(
                context: context,
                builder: (_) => const ExportFormatSheet(count: 1),
              ),
              child: const Text(_startLabel),
            ),
          ),
        ),
      );
      await tester.tap(find.text(_startLabel));
      await tester.pumpAndSettle();

      await tester.tap(find.text('ZIP archive'));
      await tester.pumpAndSettle();

      expect(result, ExportFormat.zip);
    });

    testWidgets('Given the result sheet, When each action is tapped, Then '
        'its callback runs and the file name is shown', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: ExportResultSheet(
              fileName: 'report.pdf',
              onShare: () => calls.add('share'),
              onSaveAs: () => calls.add('save'),
              onOpen: () => calls.add('open'),
            ),
          ),
        ),
      );

      expect(find.text('report.pdf'), findsOneWidget);
      await tester.tap(find.text('Share'));
      await tester.tap(find.text('Save as…'));
      await tester.tap(find.text('Open'));

      expect(calls, ['share', 'save', 'open']);
    });
  });

  group('startExportFlow -- RQ-EXP-004 / RQ-EXP-006 / DEC-SCR-008', () {
    late AppDatabase db;
    late _Share share;
    late _Opener opener;
    late ProviderContainer container;

    setUp(() async {
      db = createTestDatabase();
      share = _Share();
      opener = _Opener();
    });

    tearDown(() => db.close());

    Future<void> pumpFlow(WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              mediaStoreProvider.overrideWithValue(FakeMediaStore()),
              pdfExportServiceProvider.overrideWithValue(_Pdf()),
              zipExportServiceProvider.overrideWithValue(_Zip()),
              shareServiceProvider.overrideWithValue(share),
              saveLocationServiceProvider.overrideWithValue(_Save()),
              documentOpenerProvider.overrideWithValue(opener),
            ],
          ),
          child: localizedApp(
            Scaffold(
              body: Consumer(
                builder: (context, ref, _) => TextButton(
                  onPressed: () => startExportFlow(context, ref, [_itemId]),
                  child: const Text(_startLabel),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => container.read(itemRepositoryProvider).saveItem(makeItem()),
      );
      container.read(selectionNotifierProvider.notifier).selectAll([_itemId]);
    }

    testWidgets('Given a selection, When PDF is chosen, Then the result '
        'sheet appears, the selection mode ends and actions work', (
      tester,
    ) async {
      await pumpFlow(tester);

      await tester.tap(find.text(_startLabel));
      await tester.pumpAndSettle();
      await tester.tap(find.text('PDF report'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Export ready'), findsOneWidget);
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      expect(find.text('kasalist_report_2026-12-12_090507.pdf'), findsOneWidget);
      expect(container.read(selectionNotifierProvider).isActive, isFalse);

      await tester.tap(find.text('Share'));
      await tester.pump();
      expect(share.calls, 1);

      await tester.tap(find.text('Save as…'));
      await tester.pumpAndSettle();
      expect(find.text('Saved to $_savedPath'), findsOneWidget);

      opener.fail = true;
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not open the file'), findsOneWidget);
    });
  });
}
