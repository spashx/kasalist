// RQ-WEB-001 / RQ-EXP-001 / RQ-EXP-010 / RQ-EXP-013
// Sample report of the website: the real PDF service with demo items and the
// CC0 photos of test_screens/demo/ (see CREDITS.md). Writes
// build/demo_report/report.pdf, from which docs/assets/img/report-N.png are
// rendered at 110 dpi (page 1, room valuation page, first item page).
// Run: flutter test test_screens/demo_report_test.dart
// Generated with Claude Code

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:flutins/data/services/pdf_export_service_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/services/pdf_report_request.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/export/report_texts_builder.dart';

import '../test/helpers/fake_media_store.dart';
import '../test/helpers/fake_pdf_rasteriser.dart';
import '../test/helpers/image_factory.dart';
import '../test/helpers/item_factory.dart';

const String _outputFolder = 'build/demo_report';
const String _outputFile = '$_outputFolder/report.pdf';
const String _photoFolder = 'test_screens/demo';
const String _language = 'fr';
const int _invoiceSize = 64;

/// One item of the sample report: photo file, texts and values in euros.
/// RQ-WEB-001 / RQ-EXP-001
class _R {
  const _R(
    this.photo,
    this.name,
    this.category,
    this.room,
    this.price,
    this.value, {
    this.invoice = false,
  });
  final String photo;
  final String name;
  final String category;
  final String room;
  final int price;
  final int value;
  final bool invoice;
}

const List<_R> _items = [
  _R(
    '08.jpg',
    'Fauteuil club en cuir camel',
    'Mobilier',
    'Salon',
    890,
    990,
    invoice: true,
  ),
  _R('12.jpg', 'Radio vintage en bois', 'Audio', 'Salon', 180, 220),
  _R(
    '05.jpg',
    'Lampe à poser libellules',
    'Luminaires',
    'Bureau',
    1450,
    1800,
    invoice: true,
  ),
  _R('13.jpg', 'Appareil photo à soufflet', 'Photo', 'Bureau', 480, 650),
  _R(
    '01.jpg',
    'Bague Art nouveau, perles',
    'Bijoux',
    'Coffre',
    1290,
    1500,
    invoice: true,
  ),
  _R('15.jpg', 'Violon ancien', 'Musique', 'Chambre', 2300, 2600),
];

/// Fonts of the application, read from the source folder.
/// RQ-WEB-001 / RQ-EXP-008
Future<PdfFontData> _loadFonts() async {
  ByteData font(String name) =>
      ByteData.sublistView(File('assets/fonts/$name.ttf').readAsBytesSync());
  return PdfFontData(
    regular: font('Manrope-400'),
    bold: font('Manrope-700'),
    heading: font('Manrope-800'),
    fallbackRegular: font('Roboto-Regular'),
    fallbackBold: font('Roboto-Bold'),
  );
}

/// MediaStore writing the report into [_outputFolder].
/// RQ-WEB-001
class _DemoMediaStore extends FakeMediaStore {
  // RQ-WEB-001
  @override
  Future<String> tempDirectoryPath() async => _outputFolder;
}

/// Item built from [r]; the first one carries every descriptive field.
/// RQ-WEB-001 / RQ-EXP-001
Item _build(int index, _R r, FakeMediaStore media) {
  final id = 'report-$index';
  media.files['$id/main.jpg'] = File(
    '$_photoFolder/${r.photo}',
  ).readAsBytesSync();
  media.files['$id/facture.jpg'] = makeJpeg(_invoiceSize, _invoiceSize);
  final item = makeItem(
    id: id,
    name: r.name,
    category: r.category,
    room: r.room,
    acquisitionDate: DateTime(2025, 3, 14),
    purchasePrice: Money(r.price * 100),
    replacementValue: Money(r.value * 100),
    mediaAttachments: [
      makeAttachment(
        id: '$id-m',
        itemId: id,
        storageKey: '$id/main.jpg',
        isMainPhoto: true,
      ),
      if (r.invoice)
        makeAttachment(
          id: '$id-d',
          itemId: id,
          type: MediaType.document,
          fileName: 'facture.jpg',
          storageKey: '$id/facture.jpg',
          documentType: DocumentType.invoice,
        ),
    ],
  );
  if (index > 0) return item;
  return item.copyWith(
    brand: 'Atelier Exemple',
    model: 'Club 1930',
    serialNumber: 'FC-2024-0187',
    purchasePlace: 'Boutique Exemple, Lyon',
    condition: ItemCondition.veryGood,
    warrantyEndDate: DateTime(2027, 3, 14),
    tagIds: const ['t1', 't2'],
    notes:
        "Cuir pleine fleur, assise et dossier d'origine. Légère patine sur "
        "l'accoudoir droit, aucune déchirure.",
  );
}

// RQ-WEB-001 / RQ-EXP-001 / RQ-EXP-010 / RQ-EXP-013
void main() {
  test('Given the demo items and their photos, When the report is exported, '
      'Then the sample PDF of the website is written', () async {
    await initializeDateFormatting(_language);
    Directory(_outputFolder).createSync(recursive: true);
    final media = _DemoMediaStore();
    final items = [for (final (i, r) in _items.indexed) _build(i, r, media)];
    final path =
        await PdfExportServiceImpl(
          media,
          rasteriser: FakePdfRasteriser(),
          fontLoader: _loadFonts,
        ).exportToPdf(
          PdfReportRequest(
            items: items,
            tagNames: const {'t1': 'mobilier', 't2': 'assurance'},
            settings: const AppSettings(
              languageCode: _language,
              ownerName: 'Camille Martin',
              ownerAddress: '12 rue des Lilas\n69003 Lyon',
              insurerName: 'Assurances Exemple',
              policyNumber: 'HAB-2026-004512',
            ),
            texts: buildReportTexts(
              lookupAppLocalizations(const Locale(_language)),
            ),
          ),
        );
    File(path).renameSync(_outputFile);
    expect(File(_outputFile).lengthSync(), greaterThan(0));
  });
}
