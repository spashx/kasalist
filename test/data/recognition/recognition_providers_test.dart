// RQ-OCR-007 / DEC-OCR-003
// Unit tests for the platform binding of the recognition services.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/providers/recognition_providers.dart';

// RQ-OCR-007
void main() {
  group('Recognition providers -- RQ-OCR-007 / DEC-OCR-003', () {
    test('Given a platform other than Android, When the text recognition '
        'service provider is read, Then the service reports itself '
        'unavailable', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        container.read(textRecognitionServiceProvider).isAvailable,
        isFalse,
      );
    });
  });
}
