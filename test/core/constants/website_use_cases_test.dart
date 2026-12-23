// RQ-WEB-008
// The website lists the same use cases as the READMEs, in both languages.
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _websitePage = 'docs/index.html';
const Map<String, String> _readmeByLanguage = {
  'en': 'README.md',
  'fr': 'README.fr.md',
};

/// Row "| **title** | description |" of the use case table of a README.
/// RQ-WEB-008
final RegExp _useCaseRow = RegExp(r'^\| \*\*(.+?)\*\* \| (.+?) \|$');

// RQ-WEB-008
void main() {
  for (final MapEntry(key: language, value: readme)
      in _readmeByLanguage.entries) {
    test('Given the use cases of "$readme", When the website is read, Then '
        'it holds each title and description in "$language"', () {
      final page = File(_websitePage).readAsStringSync();
      final rows = File(
        readme,
      ).readAsLinesSync().map(_useCaseRow.firstMatch).nonNulls.toList();
      expect(rows, isNotEmpty);
      for (final row in rows) {
        expect(page, contains('data-lang="$language"'));
        expect(page, contains('>${row.group(1)}</span>'));
        expect(page, contains('>${row.group(2)}</p>'));
      }
    });
  }
}
