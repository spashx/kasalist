// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014 / RQ-SEC-004 / DEC-EXP-014 / DEC-EXP-015 / DEC-EXP-016 / DEC-EXP-017 / DEC-EXP-020 / RQ-OBJ-021
// Unit tests for PdfExportServiceImpl: file location, content and structure.
// Generated with Claude Code

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutins/data/services/pdf_export_service_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/services/pdf_report_request.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;

import '../../helpers/fake_media_store.dart';
import '../../helpers/fake_pdf_rasteriser.dart';
import '../../helpers/image_factory.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/report_texts.dart';

const String _ownerName = 'Camille Durand';
const String _photoKey = 'item-1/main.jpg';
const String _pdfHeader = '%PDF';
// RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
const String _reportPrefix = 'kasalist_report_';
const String _timestampPattern = r'\d{4}-\d{2}-\d{2}_\d{6}';
const String _usdTotal = r'$1,500.00';
const String _usdPurchase = r'$1,200.00';
const int _photoSize = 64;

final RegExp _textOperator = RegExp(r'\[\(((?:\\.|[^)\\])*)\)\]TJ');

/// Text of an uncompressed PDF: the words of every `[(word)]TJ` operator,
/// separated by spaces.
/// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
String _pdfText(String path) {
  final raw = latin1.decode(File(path).readAsBytesSync());
  return _textOperator
      .allMatches(raw)
      .map((m) => m.group(1)!.replaceAllMapped(RegExp(r'\\(.)'), (e) => e[1]!))
      .join(' ');
}

final RegExp _pageFooter = RegExp(r'Page (\d+) / (\d+)');

/// Text of each page after the cover, keyed by its "Page n / N" number:
/// every such page starts with the running [header].
/// RQ-EXP-010 / RQ-EXP-012
Map<int, String> _pageTexts(String text, String header) => {
  for (final chunk in text.split(header).skip(1))
    if (_pageFooter.firstMatch(chunk) case final match?)
      int.parse(match.group(1)!): chunk,
};

/// MediaStore whose temp directory is a real, writable folder.
/// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
class _TempMediaStore extends FakeMediaStore {
  _TempMediaStore(this.dir);

  final String dir;

  // RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
  @override
  Future<String> tempDirectoryPath() async => dir;
}

// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
void main() {
  late Directory tempDir;
  late _TempMediaStore media;

  setUpAll(() => initializeDateFormatting('en'));

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('flutins_pdf_test');
    media = _TempMediaStore(p.join(tempDir.path, 'flutins_tmp'));
    media.files[_photoKey] = makeJpeg(_photoSize, _photoSize);
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  PdfReportRequest request() {
    final withPhoto = makeItem(
      name: 'Ordinateur',
      room: 'Bureau',
      purchasePrice: const Money(120000),
      replacementValue: const Money(150000),
      mediaAttachments: [
        makeAttachment(storageKey: _photoKey, isMainPhoto: true),
        makeAttachment(
          id: 'att-2',
          type: MediaType.document,
          fileName: 'facture.pdf',
          storageKey: 'item-1/facture.pdf',
          documentType: DocumentType.invoice,
        ),
      ],
    ).copyWith(condition: ItemCondition.good, notes: 'Très bon état');
    final plain = makeItem(id: 'item-2', name: 'Lampe');
    return PdfReportRequest(
      items: [withPhoto, plain],
      tagNames: const {},
      settings: const AppSettings(currencyCode: 'USD', ownerName: _ownerName),
      texts: makeReportTexts(),
    );
  }

  PdfExportServiceImpl service() => PdfExportServiceImpl(
    media,
    rasteriser: FakePdfRasteriser(),
    compress: false,
    clock: () => DateTime(2026, 12, 12, 9, 5, 7),
  );

  group('PdfExportServiceImpl -- RQ-EXP-001 / RQ-SEC-004', () {
    test(
      'Given two items with a photo, When exported, Then a PDF named '
      'kasalist_report_<timestamp>.pdf is written in the temp directory',
      () async {
        final path = await service().exportToPdf(request());

        expect(p.dirname(path), media.dir);
        expect(
          p.basename(path),
          matches('^$_reportPrefix$_timestampPattern\\.pdf\$'),
        );
        expect(p.basename(path), '${_reportPrefix}2026-12-12_090507.pdf');
        final bytes = File(path).readAsBytesSync();
        expect(latin1.decode(bytes.sublist(0, _pdfHeader.length)), _pdfHeader);
      },
    );
  });

  group('PdfExportServiceImpl -- RQ-EXP-007 / RQ-EXP-008 / DEC-EXP-015', () {
    test(
      'Given owner settings and values, When exported, Then owner, '
      'localized labels and the formatted totals appear in the PDF',
      () async {
        final path = await service().exportToPdf(request());
        final raw = _pdfText(path);

        expect(raw, contains(_ownerName));
        expect(raw, contains(frenchOwnerLabel));
        expect(raw, contains('Valeur de remplacement'));
        expect(raw, contains(_usdTotal));
        expect(raw, contains(_usdPurchase));
        expect(raw, contains('Très bon état'));
        expect(raw, contains('facture.pdf'));
        expect(raw, contains('Type invoice'));
        // RQ-EXP-010: the cover has no footer; contents, summary, two item
        // sheets, room valuation and annex A1 follow (DEC-EXP-015).
        expect(raw, contains('Page 2 / 7'));
        expect(raw, isNot(contains('Page 1 / 7')));
      },
    );

    test(
      'Given two items, When exported, Then the summary header uses the '
      'short column labels -- RQ-EXP-007 / RQ-EXP-010 (TASK-EXP-012)',
      () async {
        final path = await service().exportToPdf(request());
        final raw = _pdfText(path);

        expect(raw, contains('Acquis le'));
        expect(raw, contains('Remplacement'));
      },
    );

    test(
      'Given a main photo, When exported, Then an image is embedded',
      () async {
        final path = await service().exportToPdf(request());
        final raw = latin1.decode(File(path).readAsBytesSync());

        expect(raw, contains('/Subtype/Image'));
      },
    );

    test('Given an unreadable photo, When exported, Then the report is '
        'still produced', () async {
      media.files.remove(_photoKey);

      final path = await service().exportToPdf(request());

      expect(File(path).existsSync(), isTrue);
    });

    // RQ-OBJ-021 / DEC-OBJ-010: incomplete items are exportable.
    test('Given an item without category nor main photo, When exported, '
        'Then the report is produced and names the item', () async {
      final base = request();
      final path = await service().exportToPdf(
        PdfReportRequest(
          items: [makeItem(id: 'item-3', name: 'Perceuse', category: '')],
          tagNames: base.tagNames,
          settings: base.settings,
          texts: base.texts,
        ),
      );

      expect(File(path).existsSync(), isTrue);
      expect(_pdfText(path), contains('Perceuse'));
    });

    test('Given empty owner settings, When exported, Then no owner line '
        'is printed', () async {
      final base = request();
      final path = await service().exportToPdf(
        PdfReportRequest(
          items: base.items,
          tagNames: base.tagNames,
          settings: const AppSettings(currencyCode: 'USD'),
          texts: base.texts,
        ),
      );
      final raw = _pdfText(path);

      expect(raw, isNot(contains(frenchOwnerLabel)));
    });
  });

  group('PdfExportServiceImpl -- RQ-EXP-010 to RQ-EXP-014 / DEC-EXP-015 / '
      'DEC-EXP-016 / DEC-EXP-020', () {
    const laptopInvoice = 'laptop/invoice.pdf';
    const bikeReceipt = 'bike/receipt.jpg';
    const sofaInvoice = 'sofa/invoice.pdf';

    MediaAttachment invoice(String key) => makeAttachment(
      id: key,
      itemId: key.split('/').first,
      type: MediaType.document,
      fileName: key.split('/').last,
      storageKey: key,
      documentType: DocumentType.invoice,
    );

    PdfReportRequest annexRequest() => PdfReportRequest(
      items: [
        makeItem(
          id: 'laptop',
          name: 'Laptop',
          room: 'Bureau',
          replacementValue: const Money(165000),
          mediaAttachments: [
            invoice(laptopInvoice),
            makeAttachment(
              id: 'manual',
              itemId: 'laptop',
              type: MediaType.document,
              fileName: 'manual.pdf',
              storageKey: 'laptop/manual.pdf',
              documentType: DocumentType.manual,
            ),
          ],
        ),
        makeItem(
          id: 'bike',
          name: 'Bike',
          replacementValue: const Money(229900),
          mediaAttachments: [invoice(bikeReceipt)],
        ),
        makeItem(
          id: 'sofa',
          name: 'Sofa',
          room: 'Salon',
          purchasePrice: const Money(124000),
          mediaAttachments: [invoice(sofaInvoice)],
        ),
      ],
      tagNames: const {},
      settings: const AppSettings(currencyCode: 'USD', ownerName: _ownerName),
      texts: makeReportTexts(),
    );

    late Map<int, String> pages;
    late String text;
    late String raw;
    late FakePdfRasteriser rasteriser;

    setUp(() async {
      media.files[laptopInvoice] = fakePdfBytes();
      media.files['laptop/manual.pdf'] = fakePdfBytes();
      media.files[bikeReceipt] = makeJpeg(_photoSize, _photoSize);
      media.files[sofaInvoice] = Uint8List.fromList(const [1, 2, 3]);
      rasteriser = FakePdfRasteriser();
      final path = await PdfExportServiceImpl(
        media,
        rasteriser: rasteriser,
        compress: false,
        clock: () => DateTime(2026, 12, 12, 9, 5, 7),
      ).exportToPdf(annexRequest());
      text = _pdfText(path);
      pages = _pageTexts(text, 'Inventaire des biens $_ownerName');
      raw = latin1.decode(File(path).readAsBytesSync());
    });

    test('Given three items, When exported, Then every page after the cover '
        'shows the title and the owner in its header and "Page n / 11" in '
        'its footer -- RQ-EXP-010', () {
      // Cover, contents, summary, 3 sheets, rooms, A1 (2 pages), A2, A3.
      expect(pages.keys, [for (var n = 2; n <= 11; n++) n]);
      expect(text, isNot(contains('Page 1 / 11')));
      expect(
        _pageFooter.allMatches(text).map((m) => m.group(2)).toSet(),
        {'11'},
      );
      expect(
        RegExp('Inventaire des biens $_ownerName').allMatches(text),
        hasLength(10),
      );
    });

    test('Given three items, When exported, Then the table of contents on '
        'page 2 lists the sections and annexes with their first page '
        '-- RQ-EXP-010 / RQ-EXP-012', () {
      final contents = pages[2]!;

      expect(contents, contains('Sommaire'));
      expect(contents, contains('Récapitulatif 3'));
      expect(contents, contains('Fiches des biens 4'));
      expect(contents, contains('Laptop 4'));
      expect(contents, contains('Sofa 6'));
      expect(contents, contains('Valorisation par pièce 7'));
      expect(contents, contains('Annexe A1 : invoice.pdf (Laptop) 8'));
      expect(contents, contains('Annexe A2 : receipt.jpg (Bike) 10'));
      expect(contents, contains('Annexe A3 : invoice.pdf (Sofa) 11'));
    });

    test('Given invoices, When exported, Then each item sheet cites its '
        'annex and first page, other documents are not annexed '
        '-- RQ-EXP-012 / RQ-EXP-011', () {
      expect(pages[4], contains('invoice.pdf - Annexe A1, page 8'));
      expect(pages[4], contains('manual.pdf'));
      expect(pages[4], isNot(contains('manual.pdf - Annexe')));
      expect(pages[5], contains('receipt.jpg - Annexe A2, page 10'));
      expect(pages[6], contains('invoice.pdf - Annexe A3, page 11'));
      expect(text, isNot(contains('Annexe A4')));
    });

    test('Given rooms, When exported, Then the room valuation follows the '
        'last sheet, lists Bureau, Salon then Sans pièce with subtotals and '
        'the grand total -- RQ-EXP-013', () {
      final rooms = pages[7]!;

      expect(rooms, contains('Valorisation par pièce'));
      expect(rooms.indexOf('Bureau'), lessThan(rooms.indexOf('Salon')));
      expect(rooms.indexOf('Salon'), lessThan(rooms.indexOf('Sans pièce')));
      expect(rooms, contains(r'Sous-total · Bureau $1,650.00'));
      expect(rooms, contains(r'Sous-total · Salon $1,240.00'));
      expect(rooms, contains(r'Sous-total · Sans pièce $2,299.00'));
      expect(rooms, contains(r'Total général $5,189.00'));
    });

    test('Given a two-page PDF invoice and an image invoice, When exported, '
        'Then annex A1 spans pages 8 and 9 under a heading naming Laptop and '
        'annex A2 embeds the image -- RQ-EXP-011', () {
      expect(pages[8], contains('Annexe A1'));
      expect(pages[8], contains('Laptop'));
      expect(pages[8], contains('Page 1 sur 2 du document'));
      expect(pages[9], contains('Page 2 sur 2 du document'));
      expect(pages[10], contains('Annexe A2'));
      expect(pages[10], contains('Bike'));
      expect(rasteriser.renderedEdges, hasLength(2));
      expect(rasteriser.cleanUps, 1);
    });

    test('Given a corrupted invoice, When exported, Then the report is '
        'produced and annex A3 names Sofa and states the document could not '
        'be included -- RQ-EXP-014', () {
      expect(pages[11], contains('Annexe A3'));
      expect(pages[11], contains('Sofa'));
      expect(
        pages[11],
        contains("Ce document n'a pas pu être inclus dans le rapport."),
      );
    });

    test('Given sections, When exported, Then the PDF carries bookmarks '
        '-- RQ-EXP-010 / DEC-EXP-016', () {
      expect(raw, contains('/Outlines'));
      expect(RegExp(r'/Title').allMatches(raw).length, greaterThan(10));
    });
  });

  group(
    'PdfExportServiceImpl -- RQ-EXP-008 / DEC-EXP-017 (embedded fonts)',
    () {
      test('Given the Manrope and Roboto assets, When exported, Then the PDF '
          'embeds the Manrope TrueType font and keeps non-Latin-1 characters '
          'renderable', () async {
        Future<ByteData> load(String name) async {
          final bytes = File('assets/fonts/$name').readAsBytesSync();
          return ByteData.sublistView(bytes);
        }

        final service = PdfExportServiceImpl(
          media,
          rasteriser: FakePdfRasteriser(),
          fontLoader: () async => PdfFontData(
            regular: await load('Manrope-400.ttf'),
            bold: await load('Manrope-700.ttf'),
            heading: await load('Manrope-800.ttf'),
            fallbackRegular: await load('Roboto-Regular.ttf'),
            fallbackBold: await load('Roboto-Bold.ttf'),
          ),
          compress: false,
        );
        final base = request();
        final path = await service.exportToPdf(
          PdfReportRequest(
            items: [base.items.first.copyWith(name: 'Œuvre d\u2019art')],
            tagNames: base.tagNames,
            settings: base.settings,
            texts: base.texts,
          ),
        );
        final raw = latin1.decode(File(path).readAsBytesSync());

        expect(raw, contains('/FontFile2'));
        expect(raw, contains('Manrope'));
      });
    },
  );
}
