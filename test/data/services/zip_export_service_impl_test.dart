// RQ-EXP-002 / RQ-EXP-005 / DEC-MED-011 / RQ-OBJ-021
// Unit tests for ZipExportServiceImpl.uniqueEntryName.
// Generated with Claude Code

import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:flutins/data/services/zip_export_service_impl.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';

/// MediaStore whose temp directory is a real, writable folder.
/// RQ-EXP-002 / RQ-EXP-005
class _TempMediaStore extends FakeMediaStore {
  _TempMediaStore(this.dir);

  final String dir;

  // RQ-EXP-002 / RQ-EXP-005
  @override
  Future<String> tempDirectoryPath() async => dir;
}

const String _name = 'media/item/photo.jpg';
const String _second = 'media/item/photo (2).jpg';
const String _third = 'media/item/photo (3).jpg';
const String _noExt = 'media/item/README';
const String _dotFolder = 'media/v1.0/README';

// RQ-EXP-002 / RQ-EXP-005
void main() {
  group('ZipExportServiceImpl.uniqueEntryName -- RQ-EXP-005', () {
    test('Given an unused name, When made unique, Then unchanged', () {
      final used = <String>{};
      expect(ZipExportServiceImpl.uniqueEntryName(_name, used), _name);
      expect(used, {_name});
    });

    test('Given duplicates, When made unique, Then counter inserted', () {
      final used = <String>{};
      final names = [
        for (var i = 0; i < 3; i++)
          ZipExportServiceImpl.uniqueEntryName(_name, used),
      ];
      expect(names, [_name, _second, _third]);
      expect(used, hasLength(3));
    });

    test('Given a name without extension, When duplicated, Then suffix', () {
      final used = <String>{};
      ZipExportServiceImpl.uniqueEntryName(_noExt, used);
      expect(ZipExportServiceImpl.uniqueEntryName(_noExt, used), '$_noExt (2)');
    });

    test('Given a dot only in the folder, When duplicated, Then suffix', () {
      final used = <String>{};
      ZipExportServiceImpl.uniqueEntryName(_dotFolder, used);
      expect(
        ZipExportServiceImpl.uniqueEntryName(_dotFolder, used),
        '$_dotFolder (2)',
      );
    });
  });

  group('ZipExportServiceImpl.exportToZip -- RQ-EXP-002 / RQ-SEC-004', () {
    late Directory tempDir;
    late _TempMediaStore media;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('flutins_zip_test');
      media = _TempMediaStore(p.join(tempDir.path, 'flutins_tmp'));
    });

    tearDown(() => tempDir.deleteSync(recursive: true));

    test('Given a PDF and two items with the same photo name, When zipped, '
        'Then the PDF is at the root, media are under media/<item>/ with '
        'unique names, and the archive is in the temp directory', () async {
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      final pdf = File(p.join(tempDir.path, 'kasalist_report_x.pdf'))
        ..writeAsBytesSync([1, 2, 3]);
      media.files['a/1.jpg'] = Uint8List.fromList([9]);
      media.files['b/2.jpg'] = Uint8List.fromList([8]);
      media.files['a/3.jpg'] = Uint8List.fromList([7]);
      final items = [
        makeItem(
          id: 'a',
          name: 'Lamp',
          mediaAttachments: [
            makeAttachment(id: '1', storageKey: 'a/1.jpg', isMainPhoto: true),
            makeAttachment(id: '3', storageKey: 'a/3.jpg'),
          ],
        ),
        makeItem(
          id: 'b',
          name: 'Desk',
          mediaAttachments: [
            makeAttachment(id: '2', storageKey: 'b/2.jpg', isMainPhoto: true),
          ],
        ),
      ];

      final path = await ZipExportServiceImpl(
        media,
      ).exportToZip(pdf.path, items);

      expect(p.dirname(path), media.dir);
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      expect(p.basename(path), startsWith('kasalist_export_'));
      expect(path, endsWith('.zip'));
      final names = ZipDecoder()
          .decodeBytes(File(path).readAsBytesSync())
          .files
          .map((f) => f.name)
          .toList();
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      expect(names, contains('kasalist_report_x.pdf'));
      expect(names, contains('media/Lamp/photo.jpg'));
      expect(names, contains('media/Lamp/photo (2).jpg'));
      expect(names, contains('media/Desk/photo.jpg'));
      expect(names.toSet(), hasLength(names.length));
    });

    // RQ-OBJ-021 / DEC-OBJ-010: incomplete items are exportable.
    test('Given an item without category nor media, When zipped, Then the '
        'archive holds the PDF only', () async {
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      final pdf = File(p.join(tempDir.path, 'kasalist_report_y.pdf'))
        ..writeAsBytesSync([1, 2, 3]);

      final path = await ZipExportServiceImpl(
        media,
      ).exportToZip(pdf.path, [makeItem(id: 'c', name: 'Drill', category: '')]);

      final names = ZipDecoder()
          .decodeBytes(File(path).readAsBytesSync())
          .files
          .map((f) => f.name)
          .toList();
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      expect(names, ['kasalist_report_y.pdf']);
    });
  });

  group('ZipExportServiceImpl names -- RQ-EXP-002 (D12)', () {
    test('Given item and file names "..", "." and empty, When zipped, Then '
        'entries stay inside media/ (D12)', () async {
      final dir = Directory.systemTemp.createTempSync('flutins_zip_d12');
      addTearDown(() => dir.deleteSync(recursive: true));
      final store = _TempMediaStore(p.join(dir.path, 'flutins_tmp'));
      final pdf = File(p.join(dir.path, 'r.pdf'))..writeAsBytesSync([1]);
      store.files['a/1.jpg'] = Uint8List.fromList([1]);
      store.files['b/2.jpg'] = Uint8List.fromList([2]);
      final items = [
        makeItem(
          id: 'a',
          name: '..',
          mediaAttachments: [
            makeAttachment(id: '1', storageKey: 'a/1.jpg', fileName: '..'),
          ],
        ),
        makeItem(
          id: 'b',
          name: '.',
          mediaAttachments: [
            makeAttachment(id: '2', storageKey: 'b/2.jpg', fileName: ''),
          ],
        ),
      ];

      final path = await ZipExportServiceImpl(
        store,
      ).exportToZip(pdf.path, items);

      final names = ZipDecoder()
          .decodeBytes(File(path).readAsBytesSync())
          .files
          .map((f) => f.name)
          .toList();
      for (final name in names) {
        expect(name.split('/'), isNot(contains('..')));
        expect(name.split('/'), isNot(contains('.')));
        expect(name.split('/'), isNot(contains('')));
      }
      expect(names, contains('media/_/_'));
    });
  });
}
