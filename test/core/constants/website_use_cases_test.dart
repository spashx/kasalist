// RQ-WEB-008
// Every use case of the website comes from the READMEs, in both languages.
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _websitePage = 'docs/index.html';
const Map<String, String> _readmeByLanguage = {
  'en': 'README.md',
  'fr': 'README.fr.md',
};

/// Title of a row "| **title** | description |" of a README table.
/// RQ-WEB-008
final RegExp _readmeTitle = RegExp(r'^\| \*\*(.+?)\*\* \|', multiLine: true);

/// Use case list of the website.
/// RQ-WEB-008
final RegExp _useCaseList = RegExp(
  r'<ul class="use-cases">.*?</ul>',
  dotAll: true,
);

// RQ-WEB-008
void main() {
  for (final MapEntry(key: language, value: readme)
      in _readmeByLanguage.entries) {
    test('Given the use cases of the website in "$language", When "$readme" '
        'is read, Then it presents each of them under the same title', () {
      final list = _useCaseList
          .firstMatch(File(_websitePage).readAsStringSync())!
          .group(0)!;
      final titles = RegExp(
        '<strong data-lang="$language"[^>]*>([^<]+)</strong>',
      ).allMatches(list).map((m) => m.group(1)).toList();
      final readmeTitles = _readmeTitle
          .allMatches(File(readme).readAsStringSync())
          .map((m) => m.group(1))
          .toSet();
      expect(titles, isNotEmpty);
      expect(readmeTitles, containsAll(titles));
    });
  }
}
