// RQ-OCR-008 / RQ-SEC-004 / DEC-OCR-012
// Unit tests for the removal of the decrypted copies left by the PDF renderer.
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:flutins/data/recognition/pdf_renderer_cache_cleaner.dart';

const String _leftPdf = 'a1b2.pdf';
const String _otherFile = 'notes.txt';
const String _rendererCache = 'pdf_renderer_cache';
const String _pageImage = 'page.png';
const String _appTemp = 'flutins_tmp';
const String _appPdf = 'export.pdf';

// RQ-OCR-008 / RQ-SEC-004
void main() {
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('ocr_clean_');
    File(p.join(temp.path, _leftPdf)).writeAsStringSync('pdf');
    File(p.join(temp.path, _otherFile)).writeAsStringSync('txt');
    final cache = Directory(p.join(temp.path, _rendererCache))..createSync();
    File(p.join(cache.path, _pageImage)).writeAsStringSync('png');
    final app = Directory(p.join(temp.path, _appTemp))..createSync();
    File(p.join(app.path, _appPdf)).writeAsStringSync('pdf');
  });

  tearDown(() => temp.delete(recursive: true));

  group('PdfRendererCacheCleaner -- DEC-OCR-012', () {
    test('Given PDF renderer leftovers on Android, When the cleanup runs, '
        'Then the root PDFs and the renderer cache are deleted '
        'and the application temporary folder is kept', () async {
      await PdfRendererCacheCleaner(
        temporaryPath: () async => temp.path,
        isAndroid: true,
      ).clean();
      expect(File(p.join(temp.path, _leftPdf)).existsSync(), isFalse);
      expect(
        Directory(p.join(temp.path, _rendererCache)).existsSync(),
        isFalse,
      );
      expect(File(p.join(temp.path, _otherFile)).existsSync(), isTrue);
      expect(File(p.join(temp.path, _appTemp, _appPdf)).existsSync(), isTrue);
    });

    test(
      'Given a platform other than Android, When the cleanup runs, '
      'Then nothing is deleted from the shared temporary directory',
      () async {
        await PdfRendererCacheCleaner(
          temporaryPath: () async => temp.path,
          isAndroid: false,
        ).clean();
        expect(File(p.join(temp.path, _leftPdf)).existsSync(), isTrue);
        expect(
          Directory(p.join(temp.path, _rendererCache)).existsSync(),
          isTrue,
        );
      },
    );
  });
}
