// RQ-MED-013 / RQ-MED-014 / DEC-MED-016 / RQ-MED-007
// Unit tests of the classification of external files into photos and documents.
// Generated with Claude Code

import 'package:flutins/domain/value_objects/external_file_batch.dart';
import 'package:flutter_test/flutter_test.dart';

// RQ-MED-013 / RQ-MED-014 / DEC-MED-016
void main() {
  group('RQ-MED-013 -- share policy (DEC-MED-016)', () {
    test('Given a shared JPEG, PNG, PDF and text file, When classified with '
        'the share policy, Then images are photos, the PDF a document and the '
        'text file ignored', () {
      final batch = ExternalFileBatch.classify([
        '/cache/front.JPG',
        '/cache/back.png',
        '/cache/invoice.pdf',
        '/cache/notes.txt',
      ], ExternalFileIntakePolicy.share);

      expect(batch.photoPaths, ['/cache/front.JPG', '/cache/back.png']);
      expect(batch.documentPaths, ['/cache/invoice.pdf']);
      expect(batch.ignoredCount, 1);
      expect(batch.isEmpty, isFalse);
      expect(batch.allPaths, [
        '/cache/front.JPG',
        '/cache/back.png',
        '/cache/invoice.pdf',
      ]);
    });

    test('Given only unsupported shared files, When classified, Then the '
        'batch is empty and counts them as ignored', () {
      final batch = ExternalFileBatch.classify([
        '/cache/clip.mp4',
        '/cache/no_extension',
      ], ExternalFileIntakePolicy.share);

      expect(batch.isEmpty, isTrue);
      expect(batch.ignoredCount, 2);
    });
  });

  // RQ-MED-013 / RQ-MED-007 / DEC-MED-016 (TASK-NFR-015): a HEIC photo is
  // handed to the photo pipeline, which rejects it with the RQ-MED-007
  // message, instead of being ignored as unsupported.
  group('RQ-MED-013 / RQ-MED-007 -- HEIC photos (DEC-MED-016)', () {
    test('Given shared "IMG_1.HEIC" and "IMG_2.heif", When classified with the '
        'share policy, Then both are photos and none is ignored', () {
      final batch = ExternalFileBatch.classify([
        '/cache/IMG_1.HEIC',
        '/cache/IMG_2.heif',
      ], ExternalFileIntakePolicy.share);

      expect(batch.photoPaths, ['/cache/IMG_1.HEIC', '/cache/IMG_2.heif']);
      expect(batch.ignoredCount, 0);
    });
  });

  group('RQ-MED-014 -- drop policy (DEC-MED-016)', () {
    test('Given dropped "invoice.pdf", "front.jpg" and "manual.docx", When '
        'classified with the drop policy, Then the image is a photo and the '
        'other files documents', () {
      final batch = ExternalFileBatch.classify([
        r'C:\Users\me\invoice.pdf',
        r'C:\Users\me\front.jpg',
        r'C:\Users\me\manual.docx',
      ], ExternalFileIntakePolicy.drop);

      expect(batch.photoPaths, [r'C:\Users\me\front.jpg']);
      expect(batch.documentPaths, [
        r'C:\Users\me\invoice.pdf',
        r'C:\Users\me\manual.docx',
      ]);
      expect(batch.ignoredCount, 0);
    });
  });
}
