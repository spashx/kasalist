// RQ-EXP-011 / RQ-EXP-014 / RQ-SEC-004 / DEC-EXP-020
// Unit tests for ReportAnnexLoader: invoice selection, numbering, PDF and
// image rendering, unreadable documents, renderer cleanup.
// Generated with Claude Code

import 'dart:typed_data';

import 'package:flutins/data/media/photo_processor.dart';
import 'package:flutins/data/services/report/report_annexes.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_media_store.dart';
import '../../../helpers/fake_pdf_rasteriser.dart';
import '../../../helpers/image_factory.dart';
import '../../../helpers/item_factory.dart';

const String _laptopInvoice = 'laptop/invoice.pdf';
const String _bikeReceipt = 'bike/receipt.jpg';
const String _bikeManual = 'bike/manual.pdf';
const String _sofaInvoice = 'sofa/invoice.pdf';
const int _receiptSize = 40;

// RQ-EXP-011 / RQ-EXP-014 / DEC-EXP-020
MediaAttachment _document(
  String key, {
  DocumentType type = DocumentType.invoice,
  String? itemId,
}) => makeAttachment(
  id: key,
  itemId: itemId ?? key.split('/').first,
  type: MediaType.document,
  fileName: key.split('/').last,
  storageKey: key,
  documentType: type,
);

// RQ-EXP-011 / RQ-EXP-014 / DEC-EXP-020
void main() {
  late FakeMediaStore media;
  late FakePdfRasteriser rasteriser;

  setUp(() {
    media = FakeMediaStore();
    rasteriser = FakePdfRasteriser();
    media.files[_laptopInvoice] = fakePdfBytes();
    media.files[_bikeReceipt] = makeJpeg(_receiptSize, _receiptSize);
    media.files[_bikeManual] = fakePdfBytes();
    media.files[_sofaInvoice] = Uint8List.fromList(const [1, 2, 3, 4]);
  });

  final laptop = makeItem(
    id: 'laptop',
    name: 'Laptop',
    mediaAttachments: [_document(_laptopInvoice)],
  );
  final bike = makeItem(
    id: 'bike',
    name: 'Bike',
    mediaAttachments: [
      makeAttachment(itemId: 'bike', isMainPhoto: true),
      _document(_bikeManual, type: DocumentType.manual),
      _document(_bikeReceipt),
    ],
  );
  final sofa = makeItem(
    id: 'sofa',
    name: 'Sofa',
    mediaAttachments: [_document(_sofaInvoice)],
  );

  group('ReportAnnexLoader -- RQ-EXP-011 / DEC-EXP-020', () {
    test('Given a two-page PDF invoice and an image invoice, When loaded, '
        'Then annex A1 holds two rendered pages, A2 one image, and other '
        'document types are not annexed', () async {
      final annexes = await ReportAnnexLoader(
        media,
        rasteriser,
      ).load([laptop, bike]);

      expect(annexes.map((a) => a.number), [1, 2]);
      expect(annexes.map((a) => a.document.fileName), [
        'invoice.pdf',
        'receipt.jpg',
      ]);
      expect(annexes.first.item.name, 'Laptop');
      expect(annexes.first.pages, hasLength(2));
      expect(annexes.last.item.name, 'Bike');
      expect(annexes.last.pages, hasLength(1));
      expect(annexes.every((a) => a.isReadable), isTrue);
    });

    test('Given a PDF invoice, When loaded, Then every page is rendered at '
        'the report photo bound, the document is closed and the renderer '
        'cache is cleaned -- RQ-SEC-004', () async {
      await ReportAnnexLoader(media, rasteriser).load([laptop]);

      expect(rasteriser.renderedEdges, [
        PhotoProcessor.reportMaxEdge,
        PhotoProcessor.reportMaxEdge,
      ]);
      expect(rasteriser.closed, 1);
      expect(rasteriser.cleanUps, 1);
    });

    test('Given no invoice, When loaded, Then no annex is built and the '
        'rasteriser is not used', () async {
      final annexes = await ReportAnnexLoader(
        media,
        rasteriser,
      ).load([makeItem()]);

      expect(annexes, isEmpty);
      expect(rasteriser.opened, 0);
    });
  });

  group('ReportAnnexLoader -- RQ-EXP-014 / DEC-EXP-020', () {
    test(
      'Given a corrupted invoice, a damaged PDF and a missing file, When '
      'loaded, Then their annexes keep their numbers but have no page',
      () async {
        media.files[_laptopInvoice] = fakePdfBytes('BROKEN');
        final ghost = makeItem(
          id: 'ghost',
          name: 'Ghost',
          mediaAttachments: [_document('ghost/missing.pdf')],
        );

        final annexes = await ReportAnnexLoader(
          media,
          rasteriser,
        ).load([sofa, laptop, ghost]);

        expect(annexes.map((a) => a.number), [1, 2, 3]);
        expect(annexes.map((a) => a.item.name), ['Sofa', 'Laptop', 'Ghost']);
        expect(annexes.any((a) => a.isReadable), isFalse);
        expect(annexes.every((a) => a.pages.isEmpty), isTrue);
        expect(rasteriser.cleanUps, 1);
      },
    );
  });
}
