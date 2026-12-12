// RQ-EXP-002 / RQ-EXP-005 / D-89
// Unit tests for ZipExportServiceImpl.uniqueEntryName.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/services/zip_export_service_impl.dart';

const String _name = 'media/item/photo.jpg';
const String _second = 'media/item/photo (2).jpg';
const String _third = 'media/item/photo (3).jpg';
const String _noExt = 'media/item/README';
const String _dotFolder = 'media/v1.0/README';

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
}
