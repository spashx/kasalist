// RQ-OCR-004 / DEC-OCR-006
// A category proposed by the item form, as seen by the field extractor.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import 'predefined_category.dart';

/// Category the item form proposes: its displayed [label] and, for a
/// predefined category, its [predefined] identity -- RQ-OCR-004 / DEC-OCR-006.
class CategoryOption {
  const CategoryOption(this.label, {this.predefined});

  final String label;
  final PredefinedCategory? predefined;
}
