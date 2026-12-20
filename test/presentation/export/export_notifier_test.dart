// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006 / DEC-SCR-008
// Unit tests for ExportNotifier state transitions and actions, with fake
// services. Rewritten for the v2.0 flow (behaviour intentionally changed:
// explicit state, ZIP generates its own PDF, share/save/open actions).
// Generated with Claude Code (v2.0 changes)

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/export_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/services/document_opener.dart';
import 'package:flutins/domain/services/pdf_export_service.dart';
import 'package:flutins/domain/services/pdf_report_request.dart';
import 'package:flutins/domain/services/save_location_service.dart';
import 'package:flutins/domain/services/share_service.dart';
import 'package:flutins/domain/services/zip_export_service.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/presentation/export/export_notifier.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/report_texts.dart';
import '../../helpers/test_database.dart';

const _itemId = 'item-001';
const _tagId = 'tag-001';
const _tagName = 'Valuable';
// RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
const _pdfPath = '/tmp/fake/kasalist_report_2026-12-12_090507.pdf';
// RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
const _zipPath = '/tmp/fake/kasalist_export_2026-12-12_090507.zip';
const _savedPath = '/user/chosen/report.pdf';
const _failure = 'boom';
const _subject = 'subject';

// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class _FakePdf implements PdfExportService {
  PdfReportRequest? request;
  bool fail = false;

  // RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
  @override
  Future<String> exportToPdf(PdfReportRequest request) async {
    this.request = request;
    if (fail) throw StateError(_failure);
    return _pdfPath;
  }
}

// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class _FakeZip implements ZipExportService {
  String? pdfPath;
  List<Item>? items;

  // RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
  @override
  Future<String> exportToZip(String pdfPath, List<Item> items) async {
    this.pdfPath = pdfPath;
    this.items = items;
    return _zipPath;
  }
}

// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class _FakeShare implements ShareService {
  String? path;
  String? subject;

  // RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
  @override
  Future<void> shareFile(String filePath, {String subject = ''}) async {
    path = filePath;
    this.subject = subject;
  }
}

// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class _FakeSave implements SaveLocationService {
  String? source;
  String? name;
  String? result = _savedPath;

  // RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
  @override
  Future<String?> saveCopy(
    String sourcePath, {
    required String suggestedName,
  }) async {
    source = sourcePath;
    name = suggestedName;
    return result;
  }
}

// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class _FakeOpener implements DocumentOpener {
  String? path;

  // RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
  @override
  Future<void> open(String filePath) async => path = filePath;
}

// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late _FakePdf pdf;
  late _FakeZip zip;
  late _FakeShare share;
  late _FakeSave save;
  late _FakeOpener opener;

  ExportNotifier notifier() => container.read(exportNotifierProvider.notifier);
  ExportState state() => container.read(exportNotifierProvider);

  setUp(() async {
    db = createTestDatabase();
    pdf = _FakePdf();
    zip = _FakeZip();
    share = _FakeShare();
    save = _FakeSave();
    opener = _FakeOpener();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        mediaStoreProvider.overrideWithValue(FakeMediaStore()),
        pdfExportServiceProvider.overrideWithValue(pdf),
        zipExportServiceProvider.overrideWithValue(zip),
        shareServiceProvider.overrideWithValue(share),
        saveLocationServiceProvider.overrideWithValue(save),
        documentOpenerProvider.overrideWithValue(opener),
      ],
    );
    container.listen(exportNotifierProvider, (_, _) {});
    await container
        .read(tagRepositoryProvider)
        .saveTag(const Tag(id: _tagId, name: _tagName));
    await container
        .read(itemRepositoryProvider)
        .saveItem(makeItem(id: _itemId).copyWith(tagIds: const [_tagId]));
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('ExportNotifier -- RQ-EXP-001 (PDF)', () {
    test('Given a fresh notifier, When read, Then the state is idle', () {
      expect(state(), isA<ExportIdle>());
    });

    test('Given an existing item, When exportPdf, Then the state is '
        'ready(pdf) and the request carries items, tags and texts', () async {
      final texts = makeReportTexts();
      final states = <ExportState>[];
      container.listen(exportNotifierProvider, (_, s) => states.add(s));

      await notifier().exportPdf([_itemId], texts);

      expect(states.first, isA<ExportGenerating>());
      final ready = state() as ExportReady;
      expect(ready.path, _pdfPath);
      expect(ready.format, ExportFormat.pdf);
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      expect(ready.fileName, 'kasalist_report_2026-12-12_090507.pdf');
      expect(pdf.request!.items.single.id, _itemId);
      expect(pdf.request!.tagNames, {_tagId: _tagName});
      expect(pdf.request!.texts, same(texts));
    });

    test('Given unknown ids, When exportPdf, Then the state is error and '
        'no PDF is generated', () async {
      await notifier().exportPdf(['missing'], makeReportTexts());

      final error = state() as ExportError;
      expect(
        error.code,
        ExportErrorCode.noItemsFound,
      ); // D-review: code, not text
      expect(pdf.request, isNull);
    });

    test('Given the PDF service throws, When exportPdf, Then the state is '
        'error with its message', () async {
      pdf.fail = true;

      await notifier().exportPdf([_itemId], makeReportTexts());

      expect((state() as ExportError).details, contains(_failure));
    });
  });

  group('ExportNotifier -- RQ-EXP-002 (ZIP)', () {
    test('Given no earlier PDF, When exportZip, Then the PDF is generated '
        'first and the state is ready(zip)', () async {
      await notifier().exportZip([_itemId], makeReportTexts());

      final ready = state() as ExportReady;
      expect(ready.path, _zipPath);
      expect(ready.format, ExportFormat.zip);
      expect(zip.pdfPath, _pdfPath);
      expect(zip.items!.single.id, _itemId);
    });
  });

  group('ExportNotifier -- RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006 (actions)', () {
    setUp(() => notifier().exportPdf([_itemId], makeReportTexts()));

    test('Given a ready file, When share, Then the share service gets the '
        'path and subject', () async {
      await notifier().share(subject: _subject);

      expect(share.path, _pdfPath);
      expect(share.subject, _subject);
    });

    test('Given a ready file, When saveAs, Then the file name is suggested '
        'and the saved path returned', () async {
      final saved = await notifier().saveAs();

      expect(saved, _savedPath);
      expect(save.source, _pdfPath);
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      expect(save.name, 'kasalist_report_2026-12-12_090507.pdf');
    });

    test(
      'Given the user cancels, When saveAs, Then null is returned',
      () async {
        save.result = null;

        expect(await notifier().saveAs(), isNull);
      },
    );

    test(
      'Given a ready file, When open, Then the opener gets the path',
      () async {
        await notifier().open();

        expect(opener.path, _pdfPath);
      },
    );

    test('Given a ready file, When reset, Then the state is idle', () {
      notifier().reset();

      expect(state(), isA<ExportIdle>());
    });

    test(
      'Given no ready file, When share, Then an ExportException is thrown',
      () async {
        notifier().reset();

        await expectLater(notifier().share(), throwsA(isA<ExportException>()));
      },
    );
  });
}
