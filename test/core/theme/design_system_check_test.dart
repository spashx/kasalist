// RQ-DSN-002 / RQ-DSN-001 / DEC-DSN-003 / RQ-EXP-010 / DEC-EXP-018
// Design-system check: no raw visual literal outside lib/core/theme/
// (FTR-DSN-001 section 0, hard rules 1 and 2).
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Source roots checked; extended by each migration task of PLAN-MIG-006 and
/// by the PDF report files (RQ-EXP-010 / DEC-EXP-018).
const List<String> _scopes = [
  'lib/core',
  'lib/main.dart',
  'lib/presentation',
  'lib/data/services/pdf_export_service_impl.dart',
  'lib/data/services/report',
];

/// Token module: the only place allowed to hold raw visual values.
const String _tokenModule = 'lib/core/theme/';

/// Folder whose durations are visual (motion); elsewhere a Duration is a
/// business delay (backup reminder, warranty window, lock grace period).
const String _presentation = 'lib/presentation/';

const String _dartExtension = '.dart';
const List<String> _generatedSuffixes = ['.g.dart', '.freezed.dart'];
const String _generatedFolder = '/generated/';

/// Constant names that hold ratios or factors, not visual values.
final RegExp _nonVisualName = RegExp(
  r'(aspect|factor|fraction|scale)$',
  caseSensitive: false,
);

/// Numeric constants that are not visual values, with the reason.
const Map<String, Set<String>> _nonVisualConstants = {
  // Image picker resolution hint (DEC-MED-012, RQ-MED-007), not a layout size.
  'lib/presentation/item_form/services/media_picker_service.dart': {
    'maxPhotoSide',
  },
};

/// Raw colour literals (hard rule 1).
final List<RegExp> _colourPatterns = [
  RegExp(r'\bColor\(0x'),
  RegExp(r'\bColor\.from(ARGB|RGBO)\('),
  RegExp(r'\bColors\.\w+'),
  // PDF colours of the report (RQ-EXP-010 / DEC-EXP-018).
  RegExp(r'\bPdfColors\.\w+'),
  RegExp(r'\bPdfColor\(0x'),
  RegExp(r'\bPdfColor\.fromHex\('),
];

/// Raw numeric visual arguments (hard rule 2).
final List<RegExp> _numericPatterns = [
  RegExp(
    r'\b(fontSize|size|elevation|strokeWidth|width|height|thickness|'
    r'spacing|runSpacing|mainAxisSpacing|crossAxisSpacing|'
    r'maxCrossAxisExtent|dimension)\s*:\s*-?\d',
  ),
  RegExp(r'\b(BorderRadius|Radius)\.circular\(\s*-?\d'),
  RegExp(r'\bEdgeInsets\.\w+\([^)]*?\b\d'),
  RegExp(r'\.with(Alpha|Opacity)\(\s*\d'),
];

final RegExp _durationPattern = RegExp(
  r'\bDuration\(\s*(milliseconds|microseconds|seconds)\s*:\s*\d',
);

/// `const double name = <expression holding a numeric literal>;`
final RegExp _rawDoubleConstant = RegExp(
  r'^\s*(?:static\s+)?const\s+double\s+(\w+)\s*=\s*([^;]*);',
  multiLine: true,
);
final RegExp _numericLiteral = RegExp(r'(?<![\w.])\d');

final RegExp _lineComment = RegExp(r'//.*$', multiLine: true);

/// Reports `path:line: text` for each raw visual literal of [source].
/// RQ-DSN-002 / DEC-DSN-003
List<String> findRawVisualLiterals(String path, String source) {
  final code = source.replaceAllMapped(
    _lineComment,
    (m) => ' ' * m.group(0)!.length,
  );
  final hits = <int>{};
  void add(int offset) =>
      hits.add('\n'.allMatches(code.substring(0, offset)).length + 1);

  final patterns = [
    ..._colourPatterns,
    ..._numericPatterns,
    if (path.startsWith(_presentation)) _durationPattern,
  ];
  for (final pattern in patterns) {
    for (final m in pattern.allMatches(code)) {
      add(m.start);
    }
  }
  for (final m in _rawDoubleConstant.allMatches(code)) {
    final name = m.group(1)!;
    if (!_nonVisualName.hasMatch(name) &&
        !(_nonVisualConstants[path]?.contains(name) ?? false) &&
        _numericLiteral.hasMatch(m.group(2)!)) {
      add(m.start + m.group(0)!.indexOf(name));
    }
  }
  final lines = source.split('\n');
  return [
    for (final line in hits.toList()..sort())
      '$path:$line: ${lines[line - 1].trim()}',
  ];
}

// RQ-DSN-002
bool _isChecked(String path) =>
    path.endsWith(_dartExtension) &&
    !path.startsWith(_tokenModule) &&
    !path.contains(_generatedFolder) &&
    !_generatedSuffixes.any(path.endsWith);

// RQ-DSN-002
Iterable<String> _scopeFiles() sync* {
  for (final scope in _scopes) {
    final type = FileSystemEntity.typeSync(scope);
    if (type == FileSystemEntityType.file) {
      yield scope;
    } else if (type == FileSystemEntityType.directory) {
      yield* Directory(scope)
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => f.path.replaceAll(r'\', '/'));
    }
  }
}

// RQ-DSN-002 / RQ-DSN-001
void main() {
  group('Raw visual literal detection -- RQ-DSN-002', () {
    const path = 'lib/presentation/x.dart';

    test('Given a raw colour, When checked, Then its line is reported', () {
      const src = 'a;\nfinal c = Color(0xFF000000);\n';
      expect(findRawVisualLiterals(path, src), [
        '$path:2: final c = Color(0xFF000000);',
      ]);
    });

    test('Given a raw PDF colour, When checked, Then its line is reported '
        '-- RQ-EXP-010 / DEC-EXP-018', () {
      const src =
          'a;\nfinal c = PdfColors.grey300;\nfinal d = PdfColor.fromHex("#fff");\n';
      expect(findRawVisualLiterals(path, src), hasLength(2));
    });

    test('Given a raw gap, When checked, Then its line is reported', () {
      const src = 'const SizedBox(height: 8),\n';
      expect(findRawVisualLiterals(path, src), hasLength(1));
    });

    test('Given a raw visual constant, When checked, Then reported', () {
      const src = '  static const double _gap = 8;\n';
      expect(findRawVisualLiterals(path, src), hasLength(1));
    });

    test('Given a token alias, When checked, Then nothing is reported', () {
      const src =
          '  static const double _gap = SemanticTokens.spaceSmall;\n'
          'const SizedBox(height: _gap),\n'
          'EdgeInsets.all(SemanticTokens.spaceDefault)\n';
      expect(findRawVisualLiterals(path, src), isEmpty);
    });

    test('Given a ratio constant or a comment, When checked, Then ignored', () {
      const src =
          '  static const double thumbnailAspect = 4 / 3;\n'
          '// SizedBox(height: 8) in a comment\n';
      expect(findRawVisualLiterals(path, src), isEmpty);
    });

    test('Given a business duration outside presentation, When checked, '
        'Then ignored', () {
      const src = 'const d = Duration(seconds: 60);\n';
      expect(findRawVisualLiterals('lib/core/x.dart', src), isEmpty);
      expect(findRawVisualLiterals(path, src), hasLength(1));
    });
  });

  test('Given the checked scopes, When scanned, Then no raw visual literal '
      '-- RQ-DSN-002', () {
    final hits = [
      for (final file in _scopeFiles().where(_isChecked))
        ...findRawVisualLiterals(file, File(file).readAsStringSync()),
    ];
    expect(hits, isEmpty, reason: hits.join('\n'));
  });
}
