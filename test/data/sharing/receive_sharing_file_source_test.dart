// RQ-MED-013 / DEC-MED-013 / DEC-MED-016
// Unit tests of the Android shared file source over a fake plugin instance.
// Generated with Claude Code

import 'dart:async';
import 'dart:io';

import 'package:flutins/data/sharing/receive_sharing_file_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// Plugin fake: configurable initial media and stream, records reset calls.
/// RQ-MED-013
class _FakePlugin extends ReceiveSharingIntent {
  _FakePlugin(this.initial);

  final List<SharedMediaFile> initial;
  final StreamController<List<SharedMediaFile>> controller =
      StreamController<List<SharedMediaFile>>.broadcast();
  int resetCount = 0;

  /// Closes the share stream -- RQ-MED-013.
  Future<void> close() => controller.close();

  // RQ-MED-013
  @override
  Future<List<SharedMediaFile>> getInitialMedia() async => initial;

  // RQ-MED-013
  @override
  Stream<List<SharedMediaFile>> getMediaStream() => controller.stream;

  // RQ-MED-013
  @override
  Future<dynamic> reset() async => resetCount++;
}

// RQ-MED-013 / DEC-MED-013
void main() {
  late Directory cache;
  late Directory outside;

  setUp(() {
    cache = Directory.systemTemp.createTempSync('share_cache');
    outside = Directory.systemTemp.createTempSync('share_outside');
  });

  tearDown(() {
    cache.deleteSync(recursive: true);
    outside.deleteSync(recursive: true);
  });

  ReceiveSharingFileSource sourceOf(_FakePlugin plugin) =>
      ReceiveSharingFileSource(
        plugin: plugin,
        cacheDirectory: () async => cache,
      );

  test('Given the application started by a share of an image, a PDF and a '
      'text, When the initial files are read, Then the image and PDF paths are '
      'returned and the plugin is reset', () async {
    final plugin = _FakePlugin([
      SharedMediaFile(path: '/c/a.jpg', type: SharedMediaType.image),
      SharedMediaFile(path: '/c/b.pdf', type: SharedMediaType.file),
      SharedMediaFile(path: 'hello', type: SharedMediaType.text),
    ]);

    final files = await sourceOf(plugin).initialFiles();

    expect(files, ['/c/a.jpg', '/c/b.pdf']);
    expect(plugin.resetCount, 1);
  });

  test('Given a running application, When a share arrives, Then the incoming '
      'stream emits its file paths', () async {
    final plugin = _FakePlugin(const []);
    final source = sourceOf(plugin);
    final next = source.incomingFiles.first;

    plugin.controller.add([
      SharedMediaFile(path: '/c/x.png', type: SharedMediaType.image),
      SharedMediaFile(path: 'https://a', type: SharedMediaType.url),
    ]);

    expect(await next, ['/c/x.png']);
    await plugin.close();
  });

  test('Given a plugin copy in the cache directory and a file outside it, '
      'When both are released, Then only the cache copy is deleted', () async {
    final copy = File(p.join(cache.path, 'invoice.pdf'))
      ..writeAsStringSync('x');
    final original = File(p.join(outside.path, 'photo.jpg'))
      ..writeAsStringSync('y');

    await sourceOf(_FakePlugin(const [])).release([copy.path, original.path]);

    expect(copy.existsSync(), isFalse);
    expect(original.existsSync(), isTrue);
  });

  test('Given a released path that no longer exists, When released, Then no '
      'error is raised', () async {
    final missing = p.join(cache.path, 'gone.jpg');

    await expectLater(
      sourceOf(_FakePlugin(const [])).release([missing]),
      completes,
    );
  });

  // RQ-MED-013 / DEC-MED-016 (TASK-NFR-015): plugin copies without extension.
  group('RQ-MED-013 -- shared files cached without extension', () {
    const List<int> jpegBytes = [0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10, 0, 0, 0, 0];
    const String pdfText = '%PDF-1.7 body';

    test('Given an image copy without extension and the MIME type '
        '"image/jpeg", When the share arrives, Then the copy is renamed with '
        'the "jpg" extension and its new path is returned', () async {
      final copy = File(p.join(cache.path, 'shared_image'))
        ..writeAsBytesSync(jpegBytes);
      final plugin = _FakePlugin([
        SharedMediaFile(
          path: copy.path,
          type: SharedMediaType.image,
          mimeType: 'image/jpeg',
        ),
      ]);

      final files = await sourceOf(plugin).initialFiles();

      expect(files, ['${copy.path}.jpg']);
      expect(File('${copy.path}.jpg').readAsBytesSync(), jpegBytes);
      expect(copy.existsSync(), isFalse);
    });

    test('Given copies without extension and without a usable MIME type, When '
        'the share arrives, Then their first bytes give "jpg" and "pdf"', () async {
      final image = File(p.join(cache.path, 'a'))..writeAsBytesSync(jpegBytes);
      final pdf = File(p.join(cache.path, 'b'))..writeAsStringSync(pdfText);
      final plugin = _FakePlugin(const []);
      final source = sourceOf(plugin);
      final next = source.incomingFiles.first;

      plugin.controller.add([
        SharedMediaFile(path: image.path, type: SharedMediaType.file),
        SharedMediaFile(
          path: pdf.path,
          type: SharedMediaType.file,
          mimeType: 'application/octet-stream',
        ),
      ]);

      expect(await next, ['${image.path}.jpg', '${pdf.path}.pdf']);
      await plugin.close();
    });

    test('Given a copy without extension of unknown content, When the share '
        'arrives, Then its path is returned unchanged (ignored later)', () async {
      final other = File(p.join(cache.path, 'c'))..writeAsStringSync('hello');
      final plugin = _FakePlugin([
        SharedMediaFile(path: other.path, type: SharedMediaType.file),
      ]);

      expect(await sourceOf(plugin).initialFiles(), [other.path]);
      expect(other.existsSync(), isTrue);
    });

    test('Given a file without extension outside the cache, When the share '
        'arrives, Then it is never renamed', () async {
      final original = File(p.join(outside.path, 'photo'))
        ..writeAsBytesSync(jpegBytes);
      final plugin = _FakePlugin([
        SharedMediaFile(
          path: original.path,
          type: SharedMediaType.image,
          mimeType: 'image/jpeg',
        ),
      ]);

      expect(await sourceOf(plugin).initialFiles(), [original.path]);
      expect(original.existsSync(), isTrue);
    });
  });
}
