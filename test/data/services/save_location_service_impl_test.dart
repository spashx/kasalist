// RQ-EXP-004 / DEC-SCR-008 / ISS-004
// Unit tests for SaveLocationServiceImpl.saveCopy (desktop copy, mobile bytes).
// Generated with Claude Code

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutins/data/services/save_location_service_impl.dart';
import 'package:path/path.dart' as p;

// RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
const String _suggested = 'kasalist_report.pdf';
const List<int> _content = [1, 2, 3, 4];

// RQ-EXP-004
void main() {
  late Directory dir;
  late String source;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('flutins_save_test');
    source = p.join(dir.path, 'source.pdf');
    File(source).writeAsBytesSync(_content);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  group('SaveLocationServiceImpl.saveCopy -- RQ-EXP-004 / ISS-004', () {
    test('Given Windows, When the user picks a path, Then the file is '
        'copied there and no bytes are passed to the dialog', () async {
      final target = p.join(dir.path, 'chosen.pdf');
      String? seenName;
      Uint8List? seenBytes;
      final service = SaveLocationServiceImpl(
        isMobile: false,
        saveFile: ({required fileName, bytes}) async {
          seenName = fileName;
          seenBytes = bytes;
          return target;
        },
      );

      final saved = await service.saveCopy(source, suggestedName: _suggested);

      expect(saved, target);
      expect(seenName, _suggested);
      expect(seenBytes, isNull);
      expect(File(target).readAsBytesSync(), _content);
    });

    test('Given Android, When saving, Then the file bytes are handed to the '
        'dialog and the returned path is reported', () async {
      Uint8List? seenBytes;
      final service = SaveLocationServiceImpl(
        isMobile: true,
        saveFile: ({required fileName, bytes}) async {
          seenBytes = bytes;
          return '/storage/emulated/0/Download/$fileName';
        },
      );

      final saved = await service.saveCopy(source, suggestedName: _suggested);

      expect(seenBytes, _content);
      expect(saved, endsWith(_suggested));
    });

    for (final mobile in [false, true]) {
      test('Given isMobile=$mobile, When the user cancels, Then null is '
          'returned', () async {
        final service = SaveLocationServiceImpl(
          isMobile: mobile,
          saveFile: ({required fileName, bytes}) async => null,
        );

        expect(
          await service.saveCopy(source, suggestedName: _suggested),
          isNull,
        );
      });
    }
  });
}
