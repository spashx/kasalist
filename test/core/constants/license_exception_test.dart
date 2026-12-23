// RQ-NFR-010
// Additional GPL permission for Google ML Kit, linked into the Android
// application without being free software.
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _libraryName = 'Google ML Kit';
const String _exceptionFile = 'LICENSE-EXCEPTION.md';
const String _permissionTitle =
    'Additional permission under GNU GPL version 3 section 7';
const List<String> _readmes = ['README.md', 'README.fr.md'];
const String _websitePage = 'docs/index.html';

// RQ-NFR-010
void main() {
  test('Given the application linked with Google ML Kit, When the licence '
      'exception is read, Then it grants the GPL section 7 permission for '
      'that library', () {
    final text = File(_exceptionFile).readAsStringSync();
    expect(text, contains(_permissionTitle));
    expect(text, contains(_libraryName));
  });

  for (final readme in _readmes) {
    test('Given "$readme", When its licence section is read, Then it names '
        'Google ML Kit and links to the exception', () {
      final text = File(readme).readAsStringSync();
      expect(text, contains(_libraryName));
      expect(text, contains('($_exceptionFile)'));
    });
  }

  test('Given the website, When its licence answer is read, Then it names '
      'Google ML Kit', () {
    expect(File(_websitePage).readAsStringSync(), contains(_libraryName));
  });
}
