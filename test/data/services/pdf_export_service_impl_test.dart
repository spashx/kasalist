// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004 / DEC-EXP-012 / DEC-EXP-014 / RQ-OBJ-021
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
import '../../helpers/image_factory.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/report_texts.dart';

const String _ownerName = 'Camille Durand';
const String _photoKey = 'item-1/main.jpg';
const String _pdfHeader = '%PDF';
const String _reportPrefix = 'flutins_report_';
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
    compress: false,
    clock: () => DateTime(2026, 12, 12, 9, 5, 7),
  );

  group('PdfExportServiceImpl -- RQ-EXP-001 / RQ-SEC-004', () {
    test(
      'Given two items with a photo, When exported, Then a PDF named '
      'flutins_report_<timestamp>.pdf is written in the temp directory',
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

  group('PdfExportServiceImpl -- RQ-EXP-007 / RQ-EXP-008 / DEC-EXP-012', () {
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
        expect(raw, contains('Page 1 / 4'));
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

  group('PdfExportServiceImpl -- RQ-EXP-008 / DEC-EXP-013 (embedded fonts)', () {
    test(
      'Given the Roboto assets, When exported, Then the PDF embeds '
      'a TrueType font and keeps non-Latin-1 characters renderable',
      () async {
        Future<ByteData> load(String name) async {
          final bytes = File('assets/fonts/$name').readAsBytesSync();
          return ByteData.sublistView(bytes);
        }

        final service = PdfExportServiceImpl(
          media,
          fontLoader: () async => PdfFontData(
            regular: await load('Roboto-Regular.ttf'),
            bold: await load('Roboto-Bold.ttf'),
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
      },
    );
  });
}
